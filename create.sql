-- Created by Vertabelo (http://vertabelo.com)
-- Last modification date: 2019-04-23 18:45:18.422

-- tables
-- Table: employee
CREATE TABLE employee (
    employeeid number(5,0)  NOT NULL,
    name varchar2(30)  NULL,
    manager char(1)  DEFAULT 0 NULL,
    CONSTRAINT employee_pk PRIMARY KEY (employeeid)
) ;

-- Table: guest
CREATE TABLE guest (
    guestid number(5,0)  NOT NULL,
    name varchar2(30)  NULL,
    email varchar2(30)  NULL,
    phone char(10)  NULL,
    address varchar2(30)  NULL,
    active CHAR(1)  NULL,
    approved CHAR(1)  NULL,
    username varchar2(30)  NULL,
    salt varchar2(10)  NULL,
    hash raw(10)  NULL,
    CONSTRAINT guest_pk PRIMARY KEY (guestid)
) ;

-- Table: payment
CREATE TABLE payment (
    paymentid number(5,0)  NOT NULL,
    type varchar2(10)  NULL,
    amount number(12,2)  NULL,
    CONSTRAINT paymenttype CHECK (type IN ('credit', 'cash', 'cheque')),
    CONSTRAINT payment_pk PRIMARY KEY (paymentid)
) ;

-- Table: rating
CREATE TABLE rating (
    ratingid number(5,0)  NOT NULL,
    roomid number(5,0)  NULL,
    guestid number(5,0)  NULL,
    score number(1,0)  NULL CHECK (score < 6),
    "date" date  NULL,
    "comment" varchar2(100)  NULL,
    CONSTRAINT rating_pk PRIMARY KEY (ratingid)
) ;

-- Table: reservation
CREATE TABLE reservation (
    reservationid number(5,5)  NOT NULL,
    guestid number(5,0)  NOT NULL,
    roomid number(5,0)  NOT NULL,
    startdate date  NULL,
    enddate date  NULL,
    CONSTRAINT reservation_pk PRIMARY KEY (reservationid)
) ;

-- Table: room
CREATE TABLE room (
    roomid number(5,0)  NOT NULL,
    roomnumber CHAR(3)  NULL,
    beds NUMBER(2,0)  NULL,
    specialization varchar2(10)  NOT NULL,
    available char(1)  NULL,
    dailyrate number(5,2)  NULL,
    CONSTRAINT room_pk PRIMARY KEY (roomid)
) ;

-- Table: roomoccupancy
CREATE TABLE roomoccupancy (
    guestid number(5,0)  NOT NULL,
    roomid number(5,0)  NOT NULL,
    startdate date  NOT NULL,
    enddate date  NOT NULL,
    paymentid number(5,0)  NOT NULL
) ;

-- Table: waitlist
CREATE TABLE waitlist (
    guestid number(5,0)  NOT NULL,
    "date" date  NOT NULL
) ;

-- foreign keys
-- Reference: rating_guest (table: rating)
ALTER TABLE rating ADD CONSTRAINT rating_guest
    FOREIGN KEY (guestid)
    REFERENCES guest (guestid);

-- Reference: rating_room (table: rating)
ALTER TABLE rating ADD CONSTRAINT rating_room
    FOREIGN KEY (roomid)
    REFERENCES room (roomid);

-- Reference: reservation_guest (table: reservation)
ALTER TABLE reservation ADD CONSTRAINT reservation_guest
    FOREIGN KEY (guestid)
    REFERENCES guest (guestid);

-- Reference: reservation_room (table: reservation)
ALTER TABLE reservation ADD CONSTRAINT reservation_room
    FOREIGN KEY (roomid)
    REFERENCES room (roomid);

-- Reference: roomoccupancy_guest (table: roomoccupancy)
ALTER TABLE roomoccupancy ADD CONSTRAINT roomoccupancy_guest
    FOREIGN KEY (guestid)
    REFERENCES guest (guestid);

-- Reference: roomoccupancy_payment (table: roomoccupancy)
ALTER TABLE roomoccupancy ADD CONSTRAINT roomoccupancy_payment
    FOREIGN KEY (paymentid)
    REFERENCES payment (paymentid);

-- Reference: roomoccupancy_room (table: roomoccupancy)
ALTER TABLE roomoccupancy ADD CONSTRAINT roomoccupancy_room
    FOREIGN KEY (roomid)
    REFERENCES room (roomid);

-- Reference: waitlist_guest (table: waitlist)
ALTER TABLE waitlist ADD CONSTRAINT waitlist_guest
    FOREIGN KEY (guestid)
    REFERENCES guest (guestid);

-- End of file.

