DELETE reservation;
DELETE  rating;
DELETE employee;
DELETE waitlist;
DELETE roomoccupancy;
DELETE  payment;
DELETE  room;
DELETE guest ;

insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (1, 100, 3, 'pool', 1, 5);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (2, 101, 1, 'pool', 1, 5);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (3, 102, 3, 'view', 1, 10);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (4, 103, 1, 'view', 1, 10);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (5, 104, 3, '', 1, 15);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (6, 105, 1, '', 1, 15);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (7, 106, 3, '', 1, 20);
insert into room (roomid, roomnumber, beds, specialization, available, dailyrate) values (8, 107, 1, '', 1, 25);

insert into employee (employeeid, name, manager, username, password, disabled) values (1, 'Seumas Churching', '1', 'user1', 'password',0);
insert into employee (employeeid, name, manager, username, password, disabled) values (2, 'April Cobbold', '0', 'user2', 'password',0);
insert into employee (employeeid, name, manager, username, password, disabled) values (3, 'asdf asdf', '1', 'user3', 'password',0);
insert into employee (employeeid, name, manager, username, password, disabled) values (4, 'qwerwqer qwerqwer', '0', 'user4', 'password',0);
insert into employee (employeeid, name, manager, username, password, disabled) values (5, 'zxczxcv zxcvzxcv', '1', 'user5', 'password',0);
insert into employee (employeeid, name, manager, username, password, disabled) values (6, '1234v b213', '0', 'user6', 'password',0);

insert into guest (guestid, name, email, phone, address, active, approved, username, password) values (1, 'Ellary Porch', 'eporch0@walmart.com', '3192979061', '30569 Gulseth Circle', 1, 1, 'user1', 'password');
insert into guest (guestid, name, email, phone, address, active, approved, username, password) values (2, 'Arin Nowland', 'anowland1@typepad.com', '6347198287', '22225 Columbus Hill', 1, 0, 'user2', 'password');
insert into guest (guestid, name, email, phone, address, active, approved, username, password) values (3, 'John doe', 'aBa.com', '1111111111', '22225 Columbus Hill', 1, 1, 'user3', 'password');
insert into guest (guestid, name, email, phone, address, active, approved, username, password) values (4, 'mary smith', 'b@b.com', '6347198287', '0123456789 Columbus Hill', 1, 1, 'user4', 'password');
insert into guest (guestid, name, email, phone, address, active, approved, username, password) values (5, 'asd fsadf asdf asdf', 'c@c.com', '9876543210', '22225 Columbus Hill', 1, 0, 'user5', 'password');

insert into payment (paymentid, type, amount) values (1, 'cheque', 320.6);
insert into payment (paymentid, type, amount) values (2, 'credit', 333.29);

insert into rating (ratingid, roomid, guestid, score, datemade, usercomment) values (1, 1, 1, 1, '12-Nov-2018', 'Vestibulum rutrum rutrum neque.');
insert into rating (ratingid, roomid, guestid, score, datemade, usercomment) values (2, 2, 2, 2, '23-Oct-2018', 'Etiam vel augue.');

insert into reservation (reservationid, guestid, roomid, startdate, enddate, canceled) values (1, 1, 1, '26-Sep-2018', '03-Mar-2019',0);
insert into reservation (reservationid, guestid, roomid, startdate, enddate, canceled) values (2, 1, 2, '03-Dec-2018', '27-JAN-2019',0);
insert into reservation (reservationid, guestid, roomid, startdate, enddate, canceled) values (3, 2, 1, '13-May-2019', '10-Sep-2019',0);

insert into roomoccupancy (guestid, roomid, startdate, enddate) values (1, 1, '21-Aug-2018', '15-Jul-2019');
insert into roomoccupancy (guestid, roomid, startdate, enddate) values (2, 2, '15-Jun-2018', '30-Sep-2019');

insert into waitlist (guestid, datemade, startdate, roomid, enddate) values (1, '10-Oct-2018','19-Oct-2018',1,'25-Oct-2018');
insert into waitlist (guestid, datemade, startdate, roomid, enddate) values (2, '11-Oct-2018','19-Oct-2018',1,'27-Oct-2018');