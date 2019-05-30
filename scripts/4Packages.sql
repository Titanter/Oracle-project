--Trigger remove reservations when deactivated
--Trigger prevent double check in
--Trigger auto add to reservation from waitlist



CREATE OR REPLACE PACKAGE exceptions AS
    reservation_exists exception;
    enddate_before_startdate exception;
    too_late exception;
    no_reservations exception;
    invalid_input exception;
    not_unique exception;
    no_permission exception;
    pragma exception_init(reservation_exists,-20000);
    pragma exception_init(enddate_before_startdate,-20001);
    pragma exception_init(too_late,-20002);
    pragma exception_init(no_reservations,-20003);
    pragma exception_init(invalid_input,-20004);
    pragma exception_init(not_unique,-19999);
    pragma exception_init(no_permission,-19998);
END exceptions;
/
CREATE OR REPLACE TRIGGER reservationNotDuplicate BEFORE INSERT ON RESERVATION FOR EACH ROW
DECLARE
    c binary_integer;
BEGIN
    SELECT COUNT(*) INTO c FROM reservation r
        WHERE (:new.startDate >= r.startDate AND :new.startDate <= r.ENDDATE)
        OR(:new.enddate >= r.startDate AND :new.enddate <= r.ENDDATE);
    
    if c > 0 THEN
        raise exceptions.reservation_exists;
    END IF;
END;
/
--Remove a reservation when account is deactivated

CREATE OR REPLACE TRIGGER removeReservation AFTER UPDATE ON guest FOR EACH ROW
BEGIN
    IF :new.active = 0 THEN
        UPDATE reservation SET canceled = 1 WHERE guestid = :new.guestid;
    END IF;
END;
/

--Auto add reservation
CREATE OR REPLACE TRIGGER autoAddReservation AFTER UPDATE ON reservation FOR EACH ROW DECLARE
    sd reservation.startdate%type;
    ed reservation.enddate%type;
    ri reservation.roomid%type;

BEGIN
    IF :NEW.canceled = 1 THEN
        SELECT startdate, enddate, roomid INTO sd, ed, ri FROM WAITLIST w 
            WHERE roomid = :new.roomid 
            AND w.startDate >= SYSDATE 
            AND ((w.startDate >= :new.startdate AND w.startDate <= :new.enddate)
                OR (w.startDate >= :new.startdate AND w.startDate <= :new.enddate))
            AND rownum = 1
            ORDER BY w.datemade;
        INSERT INTO reservation(guestid, roomid, startdate, enddate) VALUES (:new.guestid, ri, sd, ed);
    END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            dbms_output.put_line('nothing left in waitlist');
END;
/

CREATE OR REPLACE PACKAGE guestPackage AS
    FUNCTION loginGuest(username IN guest.username%type, password IN guest.password%type) return boolean;
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
    PROCEDURE addWaitlist(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type);
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type);
    PROCEDURE cancelReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, fordate IN reservation.startdate%type);
    PROCEDURE addRating(roomid IN rating.roomid%type,guestid IN rating.guestid%type, score IN rating.score%type, usercomment IN rating.usercomment%type);
END guestPackage;
/

CREATE OR REPLACE PACKAGE BODY guestPackage AS
    PROCEDURE addRating(roomid IN rating.roomid%type,guestid IN rating.guestid%type, score IN rating.score%type, usercomment IN rating.usercomment%type) AS
        BEGIN
            INSERT INTO rating(roomid, guestid, score, datemade, usercomment) VALUES (roomid, guestid, score, SYSDATE, usercomment);
        END;
    FUNCTION loginGuest(username IN guest.username%type, password IN guest.password%type) RETURN boolean AS
        p  varchar2(30);
    BEGIN
    SELECT password INTO p FROM guest g WHERE g.username = loginGuest.username AND active = 1;-- AND g.password = loginGuest.password;
        IF p = password THEN
            return true;
        ELSE 
            return false;
        END IF;
    END;
    
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type) AS
        CHECK_CONSTRAINT_VIOLATED EXCEPTION;
        PRAGMA EXCEPTION_INIT(CHECK_CONSTRAINT_VIOLATED, -2290);
    BEGIN
        INSERT INTO reservation(guestid, roomid, startdate, enddate) 
            VALUES (guestid, roomid, startdate, enddate);
        EXCEPTION
            WHEN CHECK_CONSTRAINT_VIOLATED THEN  
                raise exceptions.enddate_before_startdate;
    END;
    
    PROCEDURE addWaitlist(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type) AS
        CHECK_CONSTRAINT_VIOLATED EXCEPTION;
        PRAGMA EXCEPTION_INIT(CHECK_CONSTRAINT_VIOLATED, -2290);
    BEGIN
        INSERT INTO waitlist(guestid, datemade, startdate, enddate, roomid) 
            VALUES (guestid, SYSDATE, startdate, enddate, roomid);
        EXCEPTION
            WHEN CHECK_CONSTRAINT_VIOLATED THEN  
                raise exceptions.enddate_before_startdate;
    END;
    
    PROCEDURE cancelReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, fordate IN reservation.startdate%type) AS
        dateAtSix Date;
        reservationid NUMBER;
    BEGIN
        dbms_output.put_line('test');
        SELECT reservationid INTO cancelReservation.reservationid 
            FROM reservation r WHERE r.roomid = cancelReservation.roomid
            AND cancelReservation.fordate < r.enddate AND cancelReservation.fordate > r.startdate
            AND r.canceled = 0
            AND r.guestid = cancelReservation.guestid;
            
        select TO_DATE(
                  TO_CHAR( r.startDate, 'yyyy-mm-dd' ) || ' 18:00:00',
                  'yyyy-mm-dd hh24:mi:ss'
                ) into dateAtSix FROM reservation r WHERE r.reservationid = cancelReservation.reservationid
                AND r.canceled = 0;
        IF SYSDATE < dateAtSix THEN
            UPDATE reservation SET canceled = 1 WHERE reservationid = cancelReservation.reservationid;
        ELSE
            RAISE exceptions.too_late;
        END IF;
    EXCEPTION
        when NO_DATA_FOUND THEN
            raise exceptions.no_reservations;
    END;
    
    
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type) AS
    BEGIN
        UPDATE guest SET password = pass WHERE guest.guestId = modifyPassword.guestId;
    END;
    
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type) AS
    BEGIN
        UPDATE guest SET active = 0 WHERE guest.guestId = deactivateGuest.guestId;
    END;
    
END guestPackage;
/
CREATE OR REPLACE PACKAGE managerPackage AS 
    PROCEDURE setRate(specialization IN VARCHAR2, newRate IN NUMBER);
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
    FUNCTION managerLogin(username IN VARCHAR2, password IN VARCHAR2) RETURN BOOLEAN AS 
            Apassword VARCHAR2(30);
        BEGIN
            SELECT employee.password INTO Apassword FROM employee WHERE managerLogin.username=employee.username AND manager = 1 AND disabled = 0;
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
            UPDATE ROOM SET dailyRate = newRate WHERE roomnumber = changeRoomPrice.roomnumber;
        END;
    PROCEDURE setRate(specialization IN VARCHAR2, newRate IN NUMBER) AS
        BEGIN
            UPDATE ROOM SET dailyRate = newRate WHERE specialization= setRate.specialization;
        END;
    -- Make room available or unavailable --
    PROCEDURE changeAvailable(roomnumber IN CHAR, newAvailable IN NUMBER) AS
        BEGIN
            UPDATE ROOM SET available = newAvailable WHERE room.roomnumber = changeAvailable.roomnumber;
        END;
    
    
    -- Modify password for managers --
    PROCEDURE modifyPassword(oldpass IN VARCHAR2, newpass IN VARCHAR2) AS 
        BEGIN
            UPDATE employee SET password = newpass WHERE employee.password = oldpass;
        END;
    
    
    -- Authorize payment --
    PROCEDURE authorizePayment(guestid IN NUMBER) AS
        BEGIN 
            UPDATE guest SET approved = 1 WHERE guestid = authorizePayment.guestid;
        END;
    
    -- Deauthorize payment --
    PROCEDURE deauthorizePayment(guestid IN NUMBER) AS 
        BEGIN
            UPDATE guest SET approved = 0 WHERE guestid = deauthorizePayment.guestid;
        END;
    
    -- enable guest account --
    PROCEDURE enableGuest(guestid IN NUMBER) AS 
        BEGIN
            UPDATE guest SET active = 1 WHERE guestid = enableGuest.guestid;
        END;
    
    -- disable guest account --
    PROCEDURE disableGuest(guestid IN NUMBER) AS
        BEGIN 
            UPDATE guest SET active = 0 WHERE guestid = disableGuest.guestid;
        END;

END managerPackage;
/

CREATE OR REPLACE PACKAGE FRONTDESKPACKAGE AS

    FUNCTION EMPLOGIN(USERNAME IN VARCHAR2, PASSWORD IN VARCHAR2) RETURN BOOLEAN;
    PROCEDURE CREATESTAY(GID IN NUMBER, RID IN NUMBER);
    PROCEDURE RESERVEDSTAY(RESID IN NUMBER);
    PROCEDURE ROOMMOD(GID IN NUMBER, RID IN NUMBER);
    PROCEDURE OUTGUEST(VGID IN NUMBER, VTYPE IN VARCHAR2, VAMOUNT IN NUMBER);
    PROCEDURE PASSCHANGE(ID IN NUMBER, PASS IN VARCHAR2);
    PROCEDURE ADDGUEST (VNAME IN VARCHAR2, VEMAIL IN VARCHAR2, VPHONE IN CHAR, VADDRESS IN VARCHAR2, VUSERNAME IN VARCHAR2, VPASSWORD IN VARCHAR2);

END FRONTDESKPACKAGE;
/

CREATE OR REPLACE PACKAGE BODY FRONTDESKPACKAGE AS

    FUNCTION EMPLOGIN(USERNAME IN VARCHAR2, PASSWORD IN VARCHAR2) RETURN BOOLEAN AS
        EMPID VARCHAR2(30);
        EMPPASS VARCHAR2(30);
    BEGIN
        SELECT E.USERNAME, E.PASSWORD INTO EMPID, EMPPASS FROM EMPLOYEE E
        WHERE E.USERNAME = EMPLOGIN.USERNAME AND disabled = 0;

        IF(EMPPASS = PASSWORD) THEN
            RETURN TRUE;
        ELSE
            RETURN FALSE;
        END IF;

    END;

    PROCEDURE CREATESTAY(GID IN NUMBER, RID IN NUMBER) AS
    BEGIN
        INSERT INTO ROOMOCCUPANCY(guestid, roomid, startdate) VALUES (GID, RID, SYSDATE);
    END;


    PROCEDURE RESERVEDSTAY(RESID IN NUMBER) AS
        GID NUMBER(5,0);
        RID NUMBER(5,0);
        SDATE DATE := SYSDATE;
    BEGIN
        SELECT GUESTID, ROOMID, STARTDATE INTO GID, RID, SDATE FROM RESERVATION
        WHERE RESERVATIONID = RESID;
        INSERT INTO ROOMOCCUPANCY(guestid, roomid, startdate) VALUES (GID, RID, SDATE);
    END;


    PROCEDURE ROOMMOD(GID IN NUMBER, RID IN NUMBER) AS
    BEGIN
        UPDATE RESERVATION SET ROOMID = RID WHERE GUESTID = GID;
    END;


    PROCEDURE OUTGUEST(VGID IN NUMBER, VTYPE IN VARCHAR2, VAMOUNT IN NUMBER) AS
        payid payment.paymentid%type := payment_seq.NEXTVAL;
        app CHAR(1);
    BEGIN
    SELECT APPROVED INTO app from GUEST where guestid = vgid;
    if vType = 'cheque' AND
        app = 1 THEN
        
        INSERT INTO PAYMENT (paymentid, TYPE, AMOUNT) VALUES (payid, VTYPE, VAMOUNT);
        UPDATE ROOMOCCUPANCY SET ENDDATE = SYSDATE, PAYMENTID = PAYID WHERE GUESTID = VGID;
    ELSE
        RAISE exceptions.no_permission;
    END IF;
    END;


    PROCEDURE PASSCHANGE(ID IN NUMBER, PASS IN VARCHAR2) AS
    BEGIN
        UPDATE EMPLOYEE SET PASSWORD = PASS WHERE EMPLOYEEID = ID;
    END;

    PROCEDURE ADDGUEST (VNAME IN VARCHAR2, VEMAIL IN VARCHAR2, VPHONE IN CHAR, VADDRESS IN VARCHAR2, VUSERNAME IN VARCHAR2, VPASSWORD IN VARCHAR2) AS
        VACTIVE CHAR(1) := 1;
        VAPPROVED CHAR(1) := 0;
    BEGIN
        INSERT INTO GUEST (NAME, EMAIL, PHONE, ADDRESS, ACTIVE, APPROVED, USERNAME, PASSWORD) VALUES (VNAME, VEMAIL, VPHONE, VADDRESS, VACTIVE, VAPPROVED, VUSERNAME, VPASSWORD);
    END;

END FRONTDESKPACKAGE;
/

CREATE OR REPLACE FUNCTION guestLogin(username IN guest.username%type, password IN guest.password%type) return number AS
BEGIN
    IF guestPackage.loginGuest(username, password) = true THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/
CREATE OR REPLACE FUNCTION managerLogin(username IN employee.username%type, password IN employee.password%type) return number AS
BEGIN
    IF managerPackage.managerLogin(username, password) = true THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/
CREATE OR REPLACE FUNCTION empLogin(username IN employee.username%type, password IN employee.password%type) return number AS
BEGIN
    IF frontdeskPackage.empLogin(username, password) = true THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/