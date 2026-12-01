#1.	Find the product that has been ordered the most times.
SELECT p.pid, p.name, COUNT(c.itemid) AS order_count
FROM Product p
JOIN OrderItem oi ON p.pid = oi.pid
JOIN Contain c ON oi.itemid = c.itemid
GROUP BY p.pid, p.name
ORDER BY order_count DESC
LIMIT 1;

#2.	Find all the orders that were placed for products that are sold by stores in the city of Toronto.
SELECT DISTINCT o.*
FROM Orders o
JOIN Contain c ON o.orderNumber = c.orderNumber   # Orders + Contain - which items belong to each order
JOIN OrderItem oi ON c.itemid = oi.itemid # Contain + OrderItem - which product each item represents
JOIN Product p ON oi.pid = p.pid  # OrderItem + Product- product details and the store ID (sid) for that product.
JOIN Store s ON p.sid = s.sid # Product + Store - which store sells the product and check its city. 
WHERE s.city = 'Toronto';

#3.	Find all the details of the buyers who have a phone number that starts with the contact number 91.
SELECT u.*
FROM Buyer b
JOIN Users u ON b.userid = u.userid
WHERE u.phoneNumber LIKE '91%';

# verification command
SELECT u.userid, u.name, u.phoneNumber
FROM Buyer b
JOIN Users u ON b.userid = u.userid;


#4.Display the address, starttime and endtime of the service points in the same city as that of  userid 5

SELECT sp.streetaddr,
       sp.startTime,
       sp.endTime
FROM ServicePoint sp
WHERE sp.city IN (
    SELECT city
    FROM Address
    WHERE userid = 5 
);

# verification command 
SELECT streetaddr, city, startTime, endTime 
FROM ServicePoint;


#5.	Display the total quantity of products from store with storeid 8 in the shopping cart
SELECT SUM(sc.quantity) AS total_quantity
FROM Save_to_Shopping_Cart sc
JOIN Product p ON sc.pid = p.pid
WHERE p.sid = 8;

# verification command
SELECT sc.pid,
       p.name,
       p.sid,
       sc.quantity
FROM Save_to_Shopping_Cart sc
JOIN Product p ON sc.pid = p.pid
WHERE p.sid = 8;

#9.	Create a report of all products whose price is above average price using subquery.
SELECT * FROM Product
WHERE price > ( SELECT AVG(price) FROM Product);

#10. Create a view of all product sales in 2016.
CREATE VIEW ProductSales2016 AS
SELECT p.pid, p.name, c.quantity
FROM Product p
JOIN OrderItem oi ON p.pid = oi.pid
JOIN Contain c ON oi.itemid = c.itemid
JOIN Orders o ON c.orderNumber = o.orderNumber
WHERE YEAR(o.creationTime) = 2016;
SELECT * FROM ProductSales2016;


#verification
SELECT orderNumber
FROM Orders
WHERE YEAR(creationTime) = 2016;
SELECT itemid, quantity
FROM Contain
WHERE orderNumber IN ( SELECT orderNumber FROM Orders WHERE YEAR(creationTime) = 2016 );

#11. Retrieve all credit card payments and their associated order information
SELECT p.*, o.* FROM Payment p
JOIN Orders o ON p.orderNumber = o.orderNumber
where p.paymentMethod='Credit Card';
SELECT * FROM Payment;
SELECT * FROM Orders;

#12.	Retrieve all stores and their associated managers
SELECT s.sid, s.name AS StoreName, u.userid, u.name AS ManagerName
FROM Store s
JOIN Manage m ON s.sid = m.sid
JOIN Users u ON m.userid = u.userid;

#verify
SELECT * FROM Manage;
SELECT sid, name
FROM Store;
SELECT userid, name
FROM Users;


#13.Query the total quantity of products from store with storeid 8 in the shopping cart using a subquery.
SELECT SUM(sc.quantity) AS total_quantity
FROM Save_to_Shopping_Cart sc
JOIN Product p
ON sc.pid = p.pid
WHERE p.sid = 8;

#verification
SELECT pid FROM Product WHERE sid = 8 ;
SELECT * FROM Save_to_Shopping_Cart WHERE pid in 
(SELECT pid FROM Product WHERE sid = 8 );

#14.Find all sellers who manage more than one store.
SELECT u.userid,
       u.name,
       COUNT(m.sid) AS stores_managed
FROM Users u
JOIN Seller s ON u.userid = s.userid
JOIN Manage m ON s.userid = m.userid
GROUP BY u.userid, u.name
HAVING COUNT(m.sid) > 1;

#15.Retrieve the names of buyers who have made at least one order and have also left a comment on a product.

SELECT DISTINCT u.name
FROM Users u
JOIN Buyer b ON u.userid = b.userid
JOIN Comments c ON u.userid = c.userid
WHERE EXISTS (
    SELECT 1
    FROM Payment p
    JOIN CreditCard cc ON p.creditcardNumber = cc.cardNumber
    WHERE cc.userid = u.userid
);


#query 6 - Update payment state to 'unpaid' for orders after 2017 with total > 50
# line 111 - table order #
SELECT *
FROM Orders
WHERE YEAR(creationTime) > 2017
  AND totalAmount > 50;
# returns null.. why?

SELECT orderNumber, paymentState, creationTime, totalAmount, YEAR(creationTime) AS year
FROM Orders
ORDER BY creationTime;
#no recs after 2017.. hence we put >= 2017

SELECT *
FROM Orders
WHERE YEAR(creationTime) >= 2017
  AND totalAmount > 50;

UPDATE Orders
SET paymentState = 'unpaid'
WHERE YEAR(creationTime) >= 2017
  AND totalAmount > 50;

#verifying 
SELECT *
FROM Orders
WHERE YEAR(creationTime) >= 2017
  AND totalAmount > 50;

############ DONE ##########

#query 7 - Update name and contact phone number of address where province is Quebec and city is Montreal (line 53)
SELECT *
FROM Address
WHERE province = 'Quebec'
  AND city = 'Montreal';

UPDATE Address
SET name = 'Aileen Pratt', contactPhoneNumber = '975-453-2634'
WHERE name = 'Aileen B. Pratt'
  AND province = 'Quebec'
  AND city = 'Montreal';

############ DONE ##########

#query 8 - Delete stores opened before 2017 (line 67)
select * from store;

SELECT *
FROM Store
WHERE YEAR(startTime) < 2017;


DELETE FROM Store
WHERE YEAR(startTime) < 2017;

#store is a parent table and product and manage tables depend on it.. so we will have to delete them first.
#chain --> store( product(orderitem(contain),comments,save_to_shopping_cart), manage)

# deleting from "Manage" first: (line 186)

select * from Manage;

DELETE FROM Manage
WHERE sid IN ( 
    SELECT sid 
    FROM ( 
        SELECT sid
        FROM Store
        WHERE YEAR(startTime) < 2017
    ) AS temp 
);

#First, the innermost query finds all store IDs whose opening year is before 2017. 
#These IDs are stored in a temporary table called temp. Then the outer query retrieves 
#those IDs and checks which records in the Manage table contain those store IDs using the 
#IN operator. Finally, the DELETE statement removes those matching records from the Manage table. 
#This is done before deleting stores to avoid foreign key constraint errors.

select * from Product; 
select * from Store;
#chain --> store( product(orderitem(contain),comments,save_to_shopping_cart), manage)

DELETE FROM Contain
WHERE itemid IN (
    SELECT itemid
    FROM (
        SELECT itemid
        FROM OrderItem
        WHERE pid IN (
            SELECT pid
            FROM Product
            WHERE sid IN (
                SELECT sid
                FROM Store
                WHERE YEAR(startTime) < 2017
            )
        )
    ) AS temp
);

DELETE FROM OrderItem
WHERE pid IN (
    SELECT pid
    FROM (
        SELECT pid
        FROM Product
        WHERE sid IN (
            SELECT sid
            FROM Store
            WHERE YEAR(startTime) < 2017
        )
    ) AS temp
);

DELETE FROM Comments
WHERE pid IN (
    SELECT pid
    FROM (
        SELECT pid
        FROM Product
        WHERE sid IN (
            SELECT sid
            FROM Store
            WHERE YEAR(startTime) < 2017
        )
    ) AS temp
);

DELETE FROM Save_to_Shopping_Cart
WHERE pid IN (
    SELECT pid
    FROM (
        SELECT pid
        FROM Product
        WHERE sid IN (
            SELECT sid
            FROM Store
            WHERE YEAR(startTime) < 2017
        )
    ) AS temp
);

DELETE FROM Product
WHERE sid IN (
    SELECT sid
    FROM (
        SELECT sid
        FROM Store
        WHERE YEAR(startTime) < 2017
    ) AS temp
);
select * from Product;

DELETE FROM Store
WHERE YEAR(startTime) < 2017;
