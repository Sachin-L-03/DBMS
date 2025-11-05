-- Create a table to track UI interactions
CREATE TABLE IF NOT EXISTS UIInteractions (
    InteractionID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT,
    Action ENUM('view', 'add_to_cart', 'remove_from_cart', 'update_quantity'),
    Quantity INT,
    InteractionTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- Create trigger for updating product quantity in HarvestBatch
DELIMITER //
CREATE TRIGGER trg_after_ui_interaction
AFTER INSERT ON UIInteractions
FOR EACH ROW
BEGIN
    IF NEW.Action = 'add_to_cart' OR NEW.Action = 'update_quantity' THEN
        -- Update total quantity when items are added/updated in cart
        UPDATE Product p
        SET p.TotalQuantity = (
            SELECT COALESCE(SUM(QuantityAvailable), 0)
            FROM HarvestBatch
            WHERE ProductID = NEW.ProductID
            AND ExpiryDate > CURDATE()
        )
        WHERE p.ProductID = NEW.ProductID;
    END IF;
END//
DELIMITER ;