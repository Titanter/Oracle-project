--Trigger remove reservations when deactivated
--Trigger prevent double check in
--Trigger auto add to reservation from waitlist

CREATE OR REPLACE PACKAGE guestPackage AS
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type);
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type);
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type);
    PROCEDURE cancelReservation(guestId IN reservation.guestId%type, reservationid IN reservation.reservationid%type);
END guestPackage;

CREATE OR REPLACE PACKAGE BODY guestPackage AS
    PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type) AS
    BEGIN
        UPDATE guest SET password = pass WHERE guest.guestId = guestId;
    END;
    
    PROCEDURE deactivateGuest(guestId IN guest.guestId%type) AS
    BEGIN
        UPDATE guest SET active = 0 WHERE guest.guestId = guestId;
    END;
    
    PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type) AS
    BEGIN
        INSERT INTO reservation VALUES (reservation_seq.NEXTVAL, guestid, roomid, startdate, enddate, 0);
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
