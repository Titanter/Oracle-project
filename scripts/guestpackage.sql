--Trigger remove reservations when deactivated
--Trigger prevent double check in
--Trigger auto add to reservation from waitlist



CREATE OR REPLACE PACKAGE exceptions AS
    reservation_exists exception;
    enddate_before_startdate exception;
    pragma exception_init(reservation_exists,-20000);
    pragma exception_init(enddate_before_startdate,-20001);
END exceptions;
/
CREATE OR REPLACE TRIGGER reservationNotDuplicate BEFORE INSERT on RESERVATION FOR EACH ROW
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
CREATE OR REPLACE PACKAGE guestPackage AS
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
    PROCEDURE addWaitlist(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
   
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type);
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type);
    PROCEDURE cancelReservation(guestId IN reservation.guestId%type, reservationid IN reservation.reservationid%type);
END guestPackage;
/
CREATE OR REPLACE PACKAGE BODY guestPackage AS
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type) AS
        CHECK_CONSTRAINT_VIOLATED EXCEPTION;
        PRAGMA EXCEPTION_INIT(CHECK_CONSTRAINT_VIOLATED, -2290);
    BEGIN
        INSERT INTO reservation(reservationid, guestid, roomid, startdate, enddate, canceled) 
            VALUES (reservation_seq.NEXTVAL, guestid, roomid, startdate, enddate, 0);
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
    
    
    
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type) AS
    BEGIN
        UPDATE guest SET password = pass WHERE guest.guestId = guestId;
    END;
    
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type) AS
    BEGIN
        UPDATE guest SET active = 0 WHERE guest.guestId = guestId;
    END;
    
    
    PROCEDURE cancelReservation(guestId IN reservation.guestId%type, reservationid IN reservation.reservationid%type) AS
        dateAtSix Date;
        too_late exception;
    BEGIN
        select TO_DATE(
                  TO_CHAR( r.startDate, 'yyyy-mm-dd' ) || ' 18:00:00',
                  'yyyy-mm-dd hh24:mi:ss'
                ) into dateAtSix FROM reservation r WHERE r.reservationid = reservationid;
        IF SYSDATE < dateAtSix THEN
            UPDATE reservation SET canceled = 0 WHERE reservationid = cancelReservation.reservationid;
        ELSE
            RAISE too_late;
        END IF;
    END;
END guestPackage;
