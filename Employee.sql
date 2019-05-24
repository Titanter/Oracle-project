--CREATE OR REPLACE PACKAGE employeefunc AS 

-- employee login --
FUNCTION employeelogin(username IN VARCHAR2, password IN VARCHAR2) RETURN BOOLEAN AS 
        Apassword VARCHAR2(30);
    BEGIN
        SELECT employee.password INTO Apassword FROM employee WHERE employeelogin.username = employee.username;
        IF Apassword = password
        THEN
            dbms_output.put_line('true');
            RETURN TRUE;
        ELSE
            dbms_output.put_line('false');
            RETURN FALSE;
        END IF;
    END;

-- check in a guest account --
PROCEDURE checkinguest(name IN VARCHAR2, email IN VARCHAR2, phone IN VARCHAR2, address IN VARCHAR2, active IN VARCHAR2, approved IN VARCHAR2, username IN VARCHAR2, password IN VARCHAR2) AS
    BEGIN
        INSERT INTO GUEST VALUES(name, email, phone, address, active, approved, username, password);
    END;

-- modify reservation for a guest --
-- check if room is available --
-- change old room to available --
-- change new room to occupied --
PROCEDURE modifyreservation(reservationid IN NUMBER, newRoomid IN NUMBER) AS
    DECLARE
        currentroomid BINARY_INTEGER;
    BEGIN
        SELECT roomid INTO currentroomid FROM room;
    END;
        
-- Check out a guest --
PROCEDURE checkout(guestid IN NUMBER, roomid IN NUMBER, type IN VARCHAR2, amount IN NUMBER) AS 
    BEGIN
        UPDATE ROOM SET available = 1 WHERE room.id = roomid;
        INSERT INTO PAYMENT VALUES (paymentid.nextVal, type, amount);
        DELETE FROM GUEST WHERE guest.guestid=guestid; 
    END;


-- Modify their own password --
PROCEDURE modifyPassword(employeeid IN VARCHAR2, oldPass IN VARCHAR2, newPass IN VARCHAR2) AS
    BEGIN
        UPDATE employee SET password = newPass WHERE password = oldPass AND employee.employeeid = employeeid;
    END;
    
    
    