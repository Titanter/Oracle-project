import java.math.BigInteger;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLType;
import java.sql.Statement;
import java.sql.Types;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Scanner;

import javax.crypto.SecretKey;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class DB {
	private static Connection c;
	private static Scanner scn = new Scanner(System.in);
	/// *

	private static Connection getConnection() throws SQLException {
		Connection c = DriverManager.getConnection(
				"jdbc:oracle:thin:@198.168.52.73:1522/pdborad12c.dawsoncollege.qc.ca", "A1734097", "Kirbylol7");
		System.out.println("Connected");
		return c;
	}
	private static String deletelater = "deac";
	public static void main(String[] args) {
		try {
			boolean loop = true;
			while (loop) {
				c = getConnection();
				System.out.println("Creater guest account(create) || Guest(g) || employee(e) || manager(m)?");
				String appType = "e";// scn.nextLine();
				if (!(appType.equalsIgnoreCase("g") || appType.equalsIgnoreCase("e") || appType.equalsIgnoreCase("m")
						|| appType.equalsIgnoreCase("create")))
					continue;

				System.out.println("Username:");
				String username = "user1";// scn.nextLine();
				System.out.println("Password");
				String password = "newPass";// scn.nextLine();
				System.out.println(login(username, password, "guest"));
				SimpleDateFormat formattedDate = new SimpleDateFormat("dd-MM-yyyy");
				while (loop) {
					try {
						if (appType.equalsIgnoreCase("g")) {

							int guestId = getId(username, "guest", "username");
							System.out.println(guestId);

							System.out.println("view rooms(rooms) || make reservation(res) || add to waitlist(wait) || "
									+ "view reservations(viewres) || view previous stays(stays) || cancel reservation (cancel) || "
									+ "modify password(pass) || deactive account (deac) || (exit)");
							String response = deletelater;// scn.nextLine();

							if (response.equalsIgnoreCase("exit"))
								break;
							else if (response.equalsIgnoreCase("rooms")) {
								System.out.println("Date (DD-MM-YYYY)");
								String dateRoom = "29-08-2012";// scn.nextLine();
								java.util.Date utilDate = formattedDate.parse(dateRoom);
								Date sqlDate = new Date(utilDate.getTime());
								// Just reverse the < >
								String roomReservationJoin = "select unique roomnumber, dailyrate from reservation r JOIN room ro USING (roomid) WHERE ? > startdate AND ? < enddate";
								String roomQuery = "select unique roomnumber, dailyrate from room MINUS "
										+ roomReservationJoin;
								PreparedStatement ps = c.prepareStatement(roomQuery);
								ps.setDate(1, sqlDate);
								ps.setDate(2, sqlDate);
								ResultSet rs = ps.executeQuery();
								while (rs.next()) {
									System.out.println(rs.getString(1) + " || $" + rs.getString(2));
								}
							} else if (response.equalsIgnoreCase("res")) {
								System.out.println("Room number");
								String roomNumber = "103";// scn.nextLine();

								System.out.println("Start date (DD-MM-YYYY)");
								String startDate = "01-01-2010";// scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());

								System.out.println("End date (DD-MM-YYYY)");
								String endDate = "01-01-2010";// scn.nextLine();
								java.util.Date utilDate2 = formattedDate.parse(endDate);
								Date sqlDate2 = new Date(utilDate2.getTime());

								String call = "call guestPackage.addReservation(?,?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, guestId);
								stmt.setInt(2, getId(roomNumber, "room", "roomnumber"));
								stmt.setDate(3, sqlDate);
								stmt.setDate(4, sqlDate2);

								stmt.execute();

							} else if (response.equalsIgnoreCase("wait")) {
								System.out.println("Room number");
								String roomNumber = "103";// scn.nextLine();

								System.out.println("Start date (DD-MM-YYYY)");
								String startDate = "01-01-2010";// scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());

								System.out.println("End date (DD-MM-YYYY)");
								String endDate = "01-01-2010";// scn.nextLine();
								java.util.Date utilDate2 = formattedDate.parse(endDate);
								Date sqlDate2 = new Date(utilDate2.getTime());

								String call = "call guestPackage.addWaitlist(?,?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, guestId);
								stmt.setInt(2, getId(roomNumber, "room", "roomnumber"));
								stmt.setDate(3, sqlDate);
								stmt.setDate(4, sqlDate2);

								stmt.execute();

							} else if (response.equalsIgnoreCase("viewres")) {
								String query = "select roomnumber, startdate, enddate from reservation res JOIN room r USING (roomid) WHERE res.guestid = ? AND canceled = 0";
								PreparedStatement ps = c.prepareStatement(query);
								ps.setInt(1, guestId);
								ResultSet rs = ps.executeQuery();
								while (rs.next()) {
									System.out.println(
											rs.getString(1) + " || " + rs.getString(2) + "  TO  " + rs.getString(3));
								}

							} else if (response.equalsIgnoreCase("stays")) {
								String query = "select roomnumber, startdate, enddate from roomoccupancy ro JOIN room USING (roomid) WHERE ro.guestid = ? AND enddate IS NOT NULL";
								PreparedStatement ps = c.prepareStatement(query);
								ps.setInt(1, guestId);
								ResultSet rs = ps.executeQuery();
								while (rs.next()) {
									System.out.println(
											rs.getString(1) + " || " + rs.getString(2) + "  TO  " + rs.getString(3));
								}

							} else if (response.equalsIgnoreCase("cancel")) {
								System.out.println("Room number");
								String roomNumber = "100";// scn.nextLine();

								System.out.println("For date (DD-MM-YYYY)");
								String startDate = "15-07-2019";//scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());

								String call = "call guestPackage.cancelReservation(?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, guestId);
								stmt.setInt(2, getId(roomNumber, "room", "roomnumber"));
								stmt.setDate(3, sqlDate);

								stmt.execute();

							} else if (response.equalsIgnoreCase("pass")) {
								System.out.println("New password");
								String pass = "newpass";//scn.nextLine();

								String call = "call guestPackage.modifyPassword(?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, guestId);
								stmt.setString(2, pass);
								
								stmt.execute();

							} else if (response.equalsIgnoreCase("deac")) {

								System.out.println("Are you sure? (y/n)");
								String confirm = scn.nextLine();
								if (confirm.equalsIgnoreCase("y")) {
									String call = "call guestPackage.deactivateGuest(?)";
									CallableStatement stmt = c.prepareCall(call);
									stmt.setInt(1, guestId);
									stmt.execute();
								} else {
									System.out.println("Deactivation canceled");
								}
							} else if (response.equalsIgnoreCase("exit")) {
								break;
							} else {
								System.out.println("Invalid operation");
							}

						} else if (appType.equalsIgnoreCase("e")) {

							loop = false;
							int employeeId = getId(username, "employee", "username");
							System.out.println(
									"create guest(create) || check in guest(checkin) || modify reservation(mod) || "
											+ "check out guest(checkout) || record payment(pay)"
											+ "modify password(pass) || (exit)");
							String response = "create";// scn.nextLine();

							if (response.equalsIgnoreCase("exit")) {
								break;
							}
							else if (response.equalsIgnoreCase("create")) {

								System.out.println("Guest username");
								String gusername = "hey";// scn.nextLine();
								System.out.println("Guest password");
								String gpassword = "wow";// scn.nextLine();
								
								System.out.println("Guest name");
								String name = "man";// scn.nextLine();
								System.out.println("Guest email");
								String email = "aywow";// scn.nextLine();
								System.out.println("Guest phone");
								String phone = "1234567890";// scn.nextLine();
								System.out.println("Guest address");
								String address = "4235";// scn.nextLine();
								
								String call = "call FRONTDESKPACKAGE.ADDGUEST(?,?,?,?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setString(1, name);
								stmt.setString(2, email);
								stmt.setString(3, phone);
								stmt.setString(4, address);
								stmt.setString(5, gusername);
								stmt.setString(6, gpassword);

								System.out.println("Test");
								stmt.execute();
								System.out.println("Test");
								
							} else if (response.equalsIgnoreCase("checkin")) {

								System.out.println("From reservation(r) or scratch(s)");
								String type = "r";// scn.nextLine();
								CallableStatement stmt;
								if (type.equalsIgnoreCase("r")) {

									System.out.println("Reservation id");
									String resId = "1";// scn.nextLine();
									String call = "call frontdeskpackage.RESERVEDSTAY(?)";
									stmt = c.prepareCall(call);
									stmt.setString(1, resId);
									
									stmt.execute();
									
								} else if (type.equalsIgnoreCase("s")) {

									System.out.println("Guest username");
									String gusername = "myuser";// scn.nextLine();
									int gId = getId(gusername, "guest", "username");
									System.out.println("Room number");
									String room = "101";// scn.nextLine();
									int rId = getId(room, "room", "roomnumber");
									String call = "call frontdeskpackage.CREATESTAY(?,?)";
									stmt = c.prepareCall(call);
									stmt.setInt(1, gId);
									stmt.setInt(2, rId);
									
									stmt.execute();
									
								} else {
									System.out.println("Invalid operation");
								}
							} else if (response.equalsIgnoreCase("mod")) {
								System.out.println("Guest id");
								int guestId = 1;// scn.nextLine();
								System.out.println("Room number");
								String room = "101";// scn.nextLine();
								int rId = getId(room, "room", "roomnumber");
								String call = "call frontdeskpackage.ROOMMOD(?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, guestId);
								stmt.setInt(2, rId);
								
								stmt.execute();
								
							} else if (response.equalsIgnoreCase("checkout")) {

								System.out.println("Guest username");
								String gusername = "myuser";// scn.nextLine();
								int gId = getId(gusername, "guest", "username");
								System.out.println("Payment type (credit, cash, cheque)");
								String payType = "test";// scn.nextLine();
								while (!(payType.equalsIgnoreCase("credit") || payType.equalsIgnoreCase("cash")
										|| payType.equalsIgnoreCase("cheque"))) {
									System.out.println("Invalid type. Try again.");
									System.out.println("Payment type (credit, cash, cheque)");
									payType = "cheque";// scn.nextLine();
								}
								System.out.println("Amount");
								double amount = 69.69;// scn.nextLine();
								String call = "call frontdeskpackage.OUTGUEST(?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, gId);
								stmt.setString(2, payType);
								stmt.setDouble(3, amount);
								
								stmt.execute();
								
							} else if (response.equalsIgnoreCase("pass")) {
								System.out.println("Employee id");
								int empId = 1;// scn.nextLine();
								System.out.println("New password");
								String pass = "meme";//scn.nextLine();
								String call = "call frontdeskpackage.PASSCHANGE(?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, empId);
								stmt.setString(2, pass);
								
								stmt.execute();
								
							} else {
								System.out.println("Invalid operation");
							}

						} else if (appType.equalsIgnoreCase("m")) {
							int employeeId = getId(username, "employee", "username");

							System.out.println("review occupancy rate(occupancy) || review revenue (revenue) || "
									+ "view upcomming reservation(res) || see canceled reservations (seecancel) ||"
									+ "create employee(createemp) || edit employee (editemp) || "
									+ "disable employee(disableemp) || enable employee (enableemp) || create room (createroom) || "
									+ "set rates(setrate) || set seasonal prices (setseasonal) || see guests (guests) || authorize guest(authorize) ||"
									+ "deauthorize guest (deauthorize) || " + "modify password(pass) || (exit)");
							String response = "stays";// scn.nextLine();

							if (response.equalsIgnoreCase("exit"))
								break;
							else if (response.equalsIgnoreCase("occupancy")) {

							} else if (response.equalsIgnoreCase("revenue")) {

							} else if (response.equalsIgnoreCase("res")) {

							} else if (response.equalsIgnoreCase("seecancel")) {

							} else if (response.equalsIgnoreCase("createemp")) {

							} else if (response.equalsIgnoreCase("editemp")) {

							} else if (response.equalsIgnoreCase("disableemp")) {

							} else if (response.equalsIgnoreCase("enableemp")) {

							} else if (response.equalsIgnoreCase("createroom")) {

							} else if (response.equalsIgnoreCase("setrate")) {

							} else if (response.equalsIgnoreCase("setseasonal")) {

							} else if (response.equalsIgnoreCase("guests")) {

							} else if (response.equalsIgnoreCase("authorize")) {

							} else if (response.equalsIgnoreCase("deauthorize")) {

							} else if (response.equalsIgnoreCase("pass")) {
								System.out.println("New password");
								String pass = scn.nextLine();

								// TODO call method

							} else {
								System.out.println("Invalid operation");
							}
						}
					} catch (ParseException e) {
						System.out.println("Invalid date");
					} catch (SQLException e) {
						switch (e.getErrorCode()) {
						case 20001:
							System.out.println("End date cannot be before start date");
							break;
						case 20000:
							System.out.println("Reservation already exists for that time period");
							break;
						case 20002:
							System.out.println("Too late to cancel reservation");
							break;
						case 20003:
							System.out.println("No reservation found");
							break;
						default:
							System.out.println("Invalid input " + e.getErrorCode() + "\n" + e.getMessage());
							e.printStackTrace();
						}
					}

				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}

	}

	public static int getId(String username, String table, String field) {
		String guestIdQuery = "select " + table + "id from " + table + " g WHERE g." + field + "= ?";
		PreparedStatement guestidPS;
		try {
			guestidPS = c.prepareStatement(guestIdQuery);
			guestidPS.setString(1, username);
			ResultSet guestIdR = guestidPS.executeQuery();
			guestIdR.next();
			int guestId = guestIdR.getInt(1);
			return guestId;
		} catch (SQLException e) {
			e.printStackTrace();
			return -1;
		}

	}

	private static boolean login(String user, String pass, String type) {
		try {
			String call = "{? = call "+type+"Login(?,?)}";
			CallableStatement stmt = c.prepareCall(call);
			stmt.registerOutParameter(1, Types.INTEGER);
			stmt.setString(2, user);
			stmt.setString(3, pass);

			stmt.execute();
			return stmt.getInt(1) == 1;
		} catch (SQLException e) {
			e.printStackTrace();
			System.out.println("error logging in");
			return false;
		}
	}
}
