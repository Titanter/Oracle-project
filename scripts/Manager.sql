CREATE OR REPLACE FUNCTION managerLogin(username IN guest.username%type, password IN guest.password%type) return number AS
BEGIN
    IF managerPackage.managerLogin(username, password) = true THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/
CREATE OR REPLACE PACKAGE managerPackage AS 
    FUNCTION managerLogin(username IN VARCHAR2, password IN VARCHAR2) RETURN BOOLEAN;
    PROCEDURE createEmployee(name IN VARCHAR2, username IN VARCHAR2, manager IN CHAR, password IN VARCHAR2);
    PROCEDURE modifyEmployee(employeeid IN employee.employeeid%type, newUsername IN VARCHAR2, newName IN VARCHAR2, newManager IN CHAR, newPassword IN VARCHAR2);
    PROCEDURE disableEmployee(employeeid IN employee.employeeid%type);
    PROCEDURE enableEmployee(employeeid IN employee.employeeid%type);
    PROCEDURE createRoom(beds IN NUMBER, rNumber IN room.roomnumber%type, specialization IN VARCHAR2,  dailyRate IN NUMBER);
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
    PROCEDURE CREATEEMPLOYEE(name IN VARCHAR2, username IN VARCHAR2, manager IN CHAR, password IN VARCHAR2) AS
        UNIQUE_CONSTRAINT_VIOLATED EXCEPTION;
        PRAGMA EXCEPTION_INIT(UNIQUE_CONSTRAINT_VIOLATED, -1);
        BEGIN         
            if manager != 0 AND manager != 1 THEN
                raise exceptions.invalid_input; 
            END IF;
            INSERT INTO employee VALUES (EMPLOYEE_SEQ.NEXTVAL, name, manager, username, password, 0);
         EXCEPTION
             WHEN UNIQUE_CONSTRAINT_VIOLATED THEN  
                raise exceptions.not_unique;
         END;
        
        -- Modify the employee data --
    PROCEDURE modifyEmployee(employeeid IN employee.employeeid%type, newUsername IN VARCHAR2, newName IN VARCHAR2, newManager IN CHAR, newPassword IN VARCHAR2) AS
        BEGIN
            if newManager != 0 AND newManager != 1 THEN
                raise exceptions.invalid_input;           
           END IF;
           UPDATE employee SET username = newUsername, name = newName, manager = newManager, password = newPassword
            WHERE employee.employeeid = modifyEmployee.employeeid;
        END;
        
    -- Disable employees --
    PROCEDURE disableEmployee(employeeid IN employee.employeeid%type) AS
        BEGIN 
            UPDATE employee SET employee.disabled = 1 WHERE employee.employeeid = disableEmployee.employeeid;
        END;
    
    -- Enable employees --
    PROCEDURE enableEmployee(employeeid IN employee.employeeid%type) AS 
        BEGIN
            UPDATE employee SET employee.disabled = 0 WHERE employee.employeeid = enableEmployee.employeeid;
        END;
        
    -- Create rooms --
    PROCEDURE createRoom(beds IN NUMBER, rNumber IN room.roomnumber%type, specialization IN VARCHAR2, dailyRate IN NUMBER) AS 
        UNIQUE_CONSTRAINT_VIOLATED EXCEPTION;
        PRAGMA EXCEPTION_INIT(UNIQUE_CONSTRAINT_VIOLATED, -1);
        BEGIN
            INSERT INTO room(roomnumber, beds, specialization, dailyrate) VALUES (rNumber, beds, specialization, dailyRate);
        EXCEPTION
             WHEN UNIQUE_CONSTRAINT_VIOLATED THEN  
                raise exceptions.not_unique;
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



        
        