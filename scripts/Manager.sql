

CREATE OR REPLACE FUNCTION managerLogin(username IN guest.username%type, password IN guest.password%type) return number AS
BEGIN
    IF managerPackage.managerLogin(username, password) = true THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;

CREATE OR REPLACE PACKAGE managerPackage AS 
    FUNCTION managerLogin(username IN VARCHAR2, password IN VARCHAR2) RETURN BOOLEAN;
    PROCEDURE createEmployee(name IN VARCHAR2, username IN VARCHAR2, manager IN BOOLEAN, password IN VARCHAR2);
    PROCEDURE modifyEmployee(newUsername IN VARCHAR2, newName IN VARCHAR2, newManager IN CHAR, newPassword IN VARCHAR2);
    PROCEDURE disableEmployee(username IN VARCHAR2);
    PROCEDURE enableEmployee(username IN VARCHAR2);
    PROCEDURE createRoom(beds IN NUMBER, rNumber IN room.roomnumber%type, specialization IN VARCHAR2, available IN NUMBER, dailyRate IN NUMBER);
    PROCEDURE changeRoomPrice(roomnumber IN CHAR, newRate IN NUMBER);
    PROCEDURE changeAvailable(roomnumber IN CHAR, newAvailable IN NUMBER);
    PROCEDURE modifyPassword(oldpass IN VARCHAR2, newpass IN VARCHAR2);
    PROCEDURE authorizePayment(guestid IN NUMBER);
    PROCEDURE deauthorizePayment(guestid IN NUMBER);
    PROCEDURE enableGuest(guestid IN NUMBER);
    PROCEDURE disableGuest(guestid IN NUMBER);
    PROCEDURE createGuest(username IN guest.username%type, password IN guest.password%type, name IN guest.name%type, email IN guest.email%type, phone IN guest.phone%type, address IN guest.address%type) ;
END managerPackage;
/

CREATE OR REPLACE PACKAGE BODY managerPackage AS 
    --Manager login--
    
    FUNCTION managerLogin(username IN VARCHAR2, password IN VARCHAR2) RETURN BOOLEAN AS 
            Apassword VARCHAR2(30);
        BEGIN
            SELECT employee.password INTO Apassword FROM employee WHERE managerLogin.username=employee.username;
            dbms_output.put_line('HELLO' || Apassword);
            IF Apassword = password
            THEN
                dbms_output.put_line('true');
                RETURN TRUE;
            ELSE
                dbms_output.put_line('false');
                RETURN FALSE;
            END IF; 
        END; 
    
    PROCEDURE createGuest(username IN guest.username%type, password IN guest.password%type, name IN guest.name%type, email IN guest.email%type, phone IN guest.phone%type, address IN guest.address%type) AS
    
    BEGIN
        INSERT INTO guest(name, email, phone, address, username, password) VALUES(name, email, phone, address, username, password);
    END;
    
    --Create employees for the employee table--
    PROCEDURE CREATEEMPLOYEE(name IN VARCHAR2, username IN VARCHAR2, manager IN BOOLEAN, password IN VARCHAR2) AS
        BEGIN
            IF(manager = TRUE)
                THEN
                    INSERT INTO employee VALUES (EMPLOYEE_SEQ.NEXTVAL, name, 1, username, password, 0);
            ELSE
                    INSERT INTO employee VALUES (EMPLOYEE_SEQ.NEXTVAL, name, 0, username, password, 0);
            END IF;
        END;
        
        -- Modify the employee data --
    PROCEDURE modifyEmployee(newUsername IN VARCHAR2, newName IN VARCHAR2, newManager IN CHAR, newPassword IN VARCHAR2) AS
        BEGIN
            if newManager != 0 AND newManager != 1 THEN
                raise exceptions.invalid_input;           
           END IF;
           UPDATE employee SET employee.username = newUsername, employee.name = newName, employee.manager = newManager, employee.password = newPassword;
        END;
        
    -- Disable employees --
    PROCEDURE disableEmployee(username IN VARCHAR2) AS
        BEGIN 
            UPDATE employee SET employee.disabled = 1 WHERE employee.username = username;
        END;
    
    -- Enable employees --
    PROCEDURE enableEmployee(username IN VARCHAR2) AS 
        BEGIN
            UPDATE employee SET employee.disabled = 0 WHERE employee.username = username;
        END;
        
    -- Create rooms --
    PROCEDURE createRoom(beds IN NUMBER, rNumber IN room.roomnumber%type, specialization IN VARCHAR2, available IN NUMBER, dailyRate IN NUMBER) AS 
        BEGIN
            INSERT INTO room VALUES (room_seq.nextval,createRoom.rNumber, beds, specialization, available, dailyRate);
        END;
    
    -- Edit room pricing --
    PROCEDURE changeRoomPrice(roomnumber IN CHAR, newRate IN NUMBER) AS
        BEGIN
            UPDATE ROOM SET dailyRate = newRate WHERE room.roomnumber = roomnumber;
        END;
    
    -- Make room available or unavailable --
    PROCEDURE changeAvailable(roomnumber IN CHAR, newAvailable IN NUMBER) AS
        BEGIN
            UPDATE ROOM SET available = newAvailable WHERE room.roomnumber = roomnumber;
        END;
    
    
    -- Modify password for managers --
    PROCEDURE modifyPassword(oldpass IN VARCHAR2, newpass IN VARCHAR2) AS 
        BEGIN
            UPDATE employee SET password = newpass WHERE employee.password = oldpass;
        END;
    
    
    -- Authorize payment --
    PROCEDURE authorizePayment(guestid IN NUMBER) AS
        BEGIN 
            UPDATE guest SET approved = 1 WHERE guest.guestid = guestid;
        END;
    
    -- Deauthorize payment --
    PROCEDURE deauthorizePayment(guestid IN NUMBER) AS 
        BEGIN
            UPDATE guest SET approved = 0 WHERE guest.guestid = guestid;
        END;
    
    -- enable guest account --
    PROCEDURE enableGuest(guestid IN NUMBER) AS 
        BEGIN
            UPDATE guest SET active = 1 WHERE guest.guestid = guestid;
        END;
    
    -- disable guest account --
    PROCEDURE disableGuest(guestid IN NUMBER) AS
        BEGIN 
            UPDATE guest SET active = 0 WHERE guest.guestid = guestid;
        END;

END managerPackage;


        
    






        
        