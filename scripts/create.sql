-- Created by Vertabelo (http://vertabelo.com)
-- Last modification date: 2019-04-23 18:45:18.422

-- tables
-- Table: employee

DROP TABLE guest CASCADE CONSTRAINTS;
DROP TABLE payment CASCADE CONSTRAINTS;
DROP TABLE rating CASCADE CONSTRAINTS;
DROP TABLE reservation CASCADE CONSTRAINTS;
DROP TABLE room CASCADE CONSTRAINTS;
DROP TABLE roomoccupancy CASCADE CONSTRAINTS;
DROP TABLE waitlist CASCADE CONSTRAINTS;
DROP TABLE employee CASCADE CONSTRAINTS;

CREATE TABLE employee (
    employeeid number(5,0) DEFAULT employee_seq.NEXTVAL NULL,
    name varchar2(30)  NOT NULL,
    manager char(1)  DEFAULT 0 NOT NULL,
    username varchar2(30) UNIQUE NULL,
    password varchar2(30)  NULL,
	disabled CHAR(1),
    CONSTRAINT employee_pk PRIMARY KEY (employeeid)
) ;

-- Table: guest
CREATE TABLE guest (
    guestid number(5,0) DEFAULT guest_seq.NEXTVAL  NULL,
    name varchar2(30)  NOT NULL,
    email varchar2(30)  NOT NULL,
    phone char(10)  NOT NULL,
    address varchar2(30)  NOT NULL,
    active CHAR(1) DEFAULT '1'  NOT NULL,
    approved CHAR(1) DEFAULT '0' NOT NULL,
    username varchar2(30) UNIQUE NOT NULL,
    password varchar2(30) NOT NULL,
    CONSTRAINT guest_pk PRIMARY KEY (guestid)
) ;

-- Table: payment
CREATE TABLE payment (
    paymentid number(5,0) DEFAULT payment_seq.NEXTVAL  NULL,
    type varchar2(10)  NOT NULL,
    amount number(12,2)  NOT NULL,
    CONSTRAINT paymenttype CHECK (type IN ('credit', 'cash', 'cheque')),
    CONSTRAINT payment_pk PRIMARY KEY (paymentid)
) ;

-- Table: rating
CREATE TABLE rating (
    ratingid number(5,0) DEFAULT rating_seq.NEXTVAL  NULL,
    roomid number(5,0)  NOT NULL,
    guestid number(5,0)  NOT NULL,
    score number(1,0)  NOT NULL CHECK (score < 6),
    datemade date  NOT NULL,
    usercomment varchar2(100)  NOT NULL,
    CONSTRAINT rating_pk PRIMARY KEY (ratingid)
) ;

-- Table: reservation
CREATE TABLE reservation (
    reservationid number(5,0) DEFAULT reservation_seq.NEXTVAL  NULL,
    guestid number(5,0)  NULL,
    roomid number(5,0)  NULL,
    startdate date  NOT NULL,
    enddate date  NOT NULL,
    canceled CHAR(1) DEFAULT '0' NOT NULL,
    CONSTRAINT reservation_pk PRIMARY KEY (reservationid),
    CONSTRAINT valid_date_res CHECK(startdate <= enddate)
) ;

-- Table: room
CREATE TABLE room (
    roomid number(5,0) DEFAULT room_seq.NEXTVAL  NULL,
    roomnumber CHAR(3) UNIQUE NOT NULL,
    beds NUMBER(2,0)  NOT NULL,
    specialization varchar2(10)  NULL,
    available char(1)  NOT NULL,
    dailyrate number(5,2)  NOT NULL,
    CONSTRAINT room_pk PRIMARY KEY (roomid)
) ;

-- Table: roomoccupancy
CREATE TABLE roomoccupancy (
    guestid number(5,0)  NULL,
    roomid number(5,0)  NULL,
    startdate date  NULL,
    enddate date  NULL,
    paymentid number(5,0)  NULL,
    CONSTRAINT valid_date_ro CHECK(startdate <= enddate)
) ;

-- Table: waitlist
CREATE TABLE waitlist (
    guestid number(5,0)  NULL,
    datemade date  NOT NULL,
	startdate date NOT NULL,
    enddate date NULL,
	roomid NUMBER(5,0),
    CONSTRAINT valid_date_wait CHECK(startdate <= enddate)
);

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

