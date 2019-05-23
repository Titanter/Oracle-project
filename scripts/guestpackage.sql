--Trigger remove reservations when deactivated
--Trigger prevent double check in
--Trigger auto add to reservation from waitlist

CREATE OR REPLACE PROCEDURE modifyPassword(guestId IN guest.guestId%type, pass IN guest.password%type) AS
BEGIN
    UPDATE guest SET password = pass WHERE guest.guestId = guestId;
END;
/
CREATE OR REPLACE PROCEDURE deactivateGuest(guestId IN guest.guestId%type) AS
BEGIN
    UPDATE guest SET active = 0 WHERE guest.guestId = guestId;
END;
/
CREATE OR REPLACE PROCEDURE addReservation(guestId IN reservation.guestId%type, roomid IN reservation.roomid%type, startDate IN reservation.startdate%type, endDate IN reservation.enddate%type) AS
BEGIN
    INSERT INTO reservation VALUES (reservation_seq.NEXTVAL, guestid, roomid, startdate, enddate);
END;
/
CREATE OR REPLACE PROCEDURE cancelReservation(guestId IN reservation.guestId%type, reservationid IN reservation.reservationid%type) AS
    dateAtSix Date;
    to_late exception;
BEGIN
    select TO_DATE(
              TO_CHAR( r.startDate, 'yyyy-mm-dd' ) || ' 18:00:00',
              'yyyy-mm-dd hh24:mi:ss'
            ) into dateAtSix FROM reservation r WHERE r.reservationid = reservationid;
    IF SYSDATE < dateAtSix THEN
        DELETE FROM reservation r WHERE r.reservationid = reservationid;
    ELSE
        RAISE to_late;
    END IF;
END;
/
