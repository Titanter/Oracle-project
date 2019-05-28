--Trigger remove reservations when deactivated
--Trigger prevent double check in
--Trigger auto add to reservation from waitlist


CREATE OR REPLACE FUNCTION guestLogin(username IN guest.username%type, password IN guest.password%type) return number AS
BEGIN
    IF guestPackage.loginGuest(username, password) = true THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/
CREATE OR REPLACE PACKAGE exceptions AS
    reservation_exists exception;
    enddate_before_startdate exception;
    too_late exception;
    no_reservations exception;
    invalid_input exception;
    not_unique exception;
    pragma exception_init(reservation_exists,-20000);
    pragma exception_init(enddate_before_startdate,-20001);
    pragma exception_init(too_late,-20002);
    pragma exception_init(no_reservations,-20003);
    pragma exception_init(invalid_input,-20004);
    pragma exception_init(not_unique,-20005);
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
<<<<<<< HEAD

=======
CREATE OR REPLACE TRIGGER removeReservation BEFORE UPDATE ON reservation FOR EACH ROW
BEGIN
    DELETE FROM reservation WHERE cancelled = 1;
END;
/
>>>>>>> 6760e964b19ddb1c7eadfa4b7dad9616b69c41df

--Prevent multiple check-ins for the same room
CREATE OR REPLACE TRIGGER doubleCheckIn BEFORE UPDATE ON reservation FOR EACH ROW 
BEGIN
    IF cancelled = 0
    THEN
        dbms_output.put_line('Cannot check-in, the room is not cancelled');
    END IF;
END;   
/

--Auto add reservation
CREATE OR REPLACE TRIGGER autoAddReservation AFTER UPDATE ON waitlist FOR EACH ROW
BEGIN
    IF waitlist.startdate = CURRENT_DATE
        THEN
        INSERT INTO reservation(reservationid, startdate, enddate, canceled) VALUES (reservationid.NEXTVAL, CURRENT_DATE, waitlist.enddate, 0);
        DELETE FROM waitlist WHERE startdate = CURRENT_DATE;
    END IF;
END;
/

CREATE OR REPLACE PACKAGE guestPackage AS
    FUNCTION loginGuest(username IN guest.username%type, password IN guest.password%type) return boolean;
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
    PROCEDURE addWaitlist(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type);
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type);
    PROCEDURE cancelReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, fordate IN reservation.startdate%type);
END guestPackage;
/

CREATE OR REPLACE PACKAGE BODY guestPackage AS
    FUNCTION loginGuest(username IN guest.username%type, password IN guest.password%type) RETURN boolean AS
        p  varchar2(30);
    BEGIN
    SELECT password INTO p FROM guest g WHERE g.username = loginGuest.username;-- AND g.password = loginGuest.password;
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
