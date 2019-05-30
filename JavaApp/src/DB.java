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
				/*"jdbc:oracle:thin:@198.168.52.73:1522/pdborad12c.dawsoncollege.qc.ca"*/"jdbc:oracle:thin:@localhost:1521:xe", "SYSTEM", "Password");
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
				String appType = scn.nextLine();
				if (!(appType.equalsIgnoreCase("g") || appType.equalsIgnoreCase("e") || appType.equalsIgnoreCase("m")
						|| appType.equalsIgnoreCase("create")))
					continue;

				
				SimpleDateFormat formattedDate = new SimpleDateFormat("dd-MM-yyyy");
				System.out.println("Username:");
				String username = scn.nextLine();
				System.out.println("Password");
				String password = scn.nextLine();
				while (loop) {
					try {
						if (appType.equalsIgnoreCase("create")) {
							System.out.println("Guest username");
							String gusername = scn.nextLine();
							System.out.println("Guest password");
							String gpassword = scn.nextLine();
							
							System.out.println("Guest name");
							String name = scn.nextLine();
							System.out.println("Guest email");
							String email = scn.nextLine();
							System.out.println("Guest phone");
							String phone = scn.nextLine();
							System.out.println("Guest address");

							String address = scn.nextLine();
							
							String call = "call frontdeskpackage.ADDGUEST(?,?,?,?,?,?)";

							CallableStatement stmt = c.prepareCall(call);
							stmt.setString(1, name);
							stmt.setString(2, email);
							stmt.setString(3, phone);
							stmt.setString(4, address);
							stmt.setString(5, gusername);
							stmt.setString(6, gpassword);
							
							stmt.execute();
							break;
						}
						else if (appType.equalsIgnoreCase("g")) {
							while(!login(username, password, "guest")){
								System.out.println("Username:");
								username = scn.nextLine();
								System.out.println("Password");
								password = scn.nextLine();
							}
							
							
							int guestId = getId(username, "guest", "username");
							System.out.println(guestId);

							System.out.println("view rooms(rooms) || make reservation(res) || add to waitlist(wait) || "
									+ "view reservations(viewres) || view previous stays(stays) || cancel reservation (cancel) || "
									+ "add rating (rating) || modify password(pass) || deactive account (deac) || (exit)");
							String response = scn.nextLine();

							if (response.equalsIgnoreCase("exit"))
								break;
							else if(response.equalsIgnoreCase("rating")) {
								System.out.println("Room number");
								String roomNumber = scn.nextLine();
								System.out.println("Rating");
								int rating = Integer.parseInt(scn.nextLine());
								while(rating >5 || rating < 0) {
									System.out.println("Invalid number, please input a new rating");
									rating = Integer.parseInt(scn.nextLine());
								}
								System.out.println("Comment");
								String comment = scn.nextLine();
								
								String call = "call guestPackage.addRating(?,?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, getId(roomNumber, "room", "roomnumber"));
								stmt.setInt(2, getId(username, "guest", "username"));
								stmt.setInt(3, rating);
								stmt.setString(4, comment);

								stmt.execute();
							}
							else if (response.equalsIgnoreCase("rooms")) {
								System.out.println("Date (DD-MM-YYYY)");
								String dateRoom = scn.nextLine();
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
								String roomNumber = scn.nextLine();

								System.out.println("Start date (DD-MM-YYYY)");
								String startDate = scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());

								System.out.println("End date (DD-MM-YYYY)");
								String endDate = scn.nextLine();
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
								String roomNumber = scn.nextLine();

								System.out.println("Start date (DD-MM-YYYY)");
								String startDate = scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());

								System.out.println("End date (DD-MM-YYYY)");
								String endDate = scn.nextLine();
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
								String roomNumber = scn.nextLine();

								System.out.println("For date (DD-MM-YYYY)");
								String startDate =scn.nextLine();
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
								String pass =scn.nextLine();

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
							while(!login(username, password, "emp")){
								System.out.println("Username:");
								username = scn.nextLine();
								System.out.println("Password");
								password = scn.nextLine();
							}
							int employeeId = getId(username, "employee", "username");
							System.out.println(
									"create guest(create) || check in guest(checkin) || modify reservation(mod) || "
											+ "check out guest(checkout) || modify password(pass) || (exit)");
							String response =  scn.nextLine();

							if (response.equalsIgnoreCase("exit")) {
								break;
							}
							else if (response.equalsIgnoreCase("create")) {

								System.out.println("Guest username");
								String gusername = scn.nextLine();
								System.out.println("Guest password");
								String gpassword = scn.nextLine();
								
								System.out.println("Guest name");
								String name = scn.nextLine();
								System.out.println("Guest email");
								String email = scn.nextLine();
								System.out.println("Guest phone");
								String phone = scn.nextLine();
								System.out.println("Guest address");

								String address = scn.nextLine();
								
								String call = "call frontdeskpackage.ADDGUEST(?,?,?,?,?,?)";

								CallableStatement stmt = c.prepareCall(call);
								stmt.setString(1, name);
								stmt.setString(2, email);
								stmt.setString(3, phone);
								stmt.setString(4, address);
								stmt.setString(5, gusername);
								stmt.setString(6, gpassword);
								
								stmt.execute();
								
							} else if (response.equalsIgnoreCase("checkin")) {

								System.out.println("From reservation(r) or scratch(s)");
								String type = scn.nextLine();
								CallableStatement stmt;
								if (type.equalsIgnoreCase("r")) {

									System.out.println("Reservation id");
									int resId = Integer.parseInt(scn.nextLine());
									String call = "call frontdeskpackage.RESERVEDSTAY(?)";
									stmt = c.prepareCall(call);
									stmt.setInt(1, resId);
									
									stmt.execute();
									
								} else if (type.equalsIgnoreCase("s")) {

									System.out.println("Guest username");
									String gusername = scn.nextLine();
									int gId = getId(gusername, "guest", "username");
									System.out.println("Room number");
									String room = scn.nextLine();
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
								System.out.println("Guest username");
								String guestUser = scn.nextLine();
								System.out.println("New room number");
								String room = scn.nextLine();
								int rId = getId(room, "room", "roomnumber");
								String call = "call frontdeskpackage.ROOMMOD(?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, getId(guestUser, "guest", "username"));
								stmt.setInt(2, rId);
								
								stmt.execute();
								
							} else if (response.equalsIgnoreCase("checkout")) {

								System.out.println("Guest username");
								String gusername = scn.nextLine();
								int gId = getId(gusername, "guest", "username");
								System.out.println("Payment type (credit, cash, cheque)");
								String payType = scn.nextLine();
								while (!(payType.equalsIgnoreCase("credit") || payType.equalsIgnoreCase("cash")
										|| payType.equalsIgnoreCase("cheque"))) {
									System.out.println("Invalid type. Try again.");
									System.out.println("Payment type (credit, cash, cheque)");
									payType = scn.nextLine();
								}
								System.out.println("Amount");
								double amount = Double.parseDouble(scn.nextLine());
								String call = "call frontdeskpackage.OUTGUEST(?,?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, gId);
								stmt.setString(2, payType);
								stmt.setDouble(3, amount);
								
								stmt.execute();
								
							} else if (response.equalsIgnoreCase("pass")) {
								System.out.println("New password");
								String pass =scn.nextLine();

								String call = "call frontdeskPackage.passchange(?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, getId(username, "employee", "username"));
								stmt.setString(2, pass);

								stmt.execute();
								
							} else {
								System.out.println("Invalid operation");
							}

						} 


						else if (appType.equalsIgnoreCase("m")) {
							while(!login(username, password, "manager")){
								System.out.println("Username:");
								username = scn.nextLine();
								System.out.println("Password");
								password = scn.nextLine();
							}
							
							int employeeId = getId(username, "employee", "username");

							System.out.println("review occupancy rate(occupancy) || review revenue (revenue) || "
									+ "view upcomming reservation(res) || see canceled reservations (seecancel) ||"
									+ "create employee(createemp) || edit employee (editemp) || "
									+ "disable employee(disableemp) || enable employee (enableemp) || create room (createroom) || "
									+ "set rates(setrate) || see guests (guests) || authorize guest(authorize) ||"
									+ "deauthorize guest (deauthorize) || enable(enable) || disable guest(disable)" + 
									"modify password(pass) || (exit)");





							String response = scn.nextLine();

							if (response.equalsIgnoreCase("exit"))
								break;
							else if (response.equalsIgnoreCase("occupancy")) {
								System.out.println("For year");
								String year = scn.nextLine();

								String query = "select COUNT(*) from roomoccupancy " + 
										"WHERE (select to_char(enddate, 'YYYY') from dual) >= ? " + 
										"AND (select to_char(startdate, 'YYYY') from dual) <= ?";
								PreparedStatement ps = c.prepareStatement(query);
								ps.setString(1, year);
								ps.setString(2, year);

								ResultSet rs = ps.executeQuery();
								if(rs.next())
									System.out.println(rs.getString(1) +" stays");
								else 
									System.out.println("There were no stays");


							} else if (response.equalsIgnoreCase("revenue")) {
								System.out.println("For year");
								String year = scn.nextLine();

								String query = "SELECT (enddate-startdate + 1) * r.dailyrate FROM roomoccupancy ro " + 
										"    JOIN room r USING (roomid) " + 
										"    WHERE (select to_char(enddate, 'YYYY') from dual) = ?";
								PreparedStatement ps = c.prepareStatement(query);
								ps.setString(1, year);

								ResultSet rs = ps.executeQuery();
								if(rs.next())
									System.out.println("$"+rs.getString(1));
								else 
									System.out.println("No money");
							} else if (response.equalsIgnoreCase("res")) {								
								String query = "SELECT startdate, enddate, name, roomnumber FROM reservation r " 
										+ " JOIN room USING (roomid) "
										+ " JOIN guest USING (guestid)"
										+ "    WHERE r.canceled = 0 AND r.startdate > SYSDATE ";
								PreparedStatement ps = c.prepareStatement(query);

								ResultSet rs = ps.executeQuery();
								while(rs.next()) {
									System.out.println(rs.getDate("startdate") + " to "+rs.getDate("enddate") + " for "+rs.getString("name") +" in room "+rs.getString("roomnumber"));
								}
							} else if (response.equalsIgnoreCase("seecancel")) {
								String query = "SELECT startdate, enddate, name, roomnumber FROM reservation r \r\n" 
										+ " JOIN room USING (roomid) "
										+ " JOIN guest USING (guestid)"
										+ "    WHERE r.canceled = 1";
								PreparedStatement ps = c.prepareStatement(query);

								ResultSet rs = ps.executeQuery();
								while(rs.next()) {
									System.out.println(rs.getDate("startdate") + " to "+rs.getDate("enddate") + " for "+rs.getString("name") +" in room "+rs.getString("roomnumber"));
								}

							} else if (response.equalsIgnoreCase("createemp")) {
								System.out.println("Name");
								String name = scn.nextLine();
								System.out.println("Is manager (y/n)");
								String manager = scn.nextLine();
								System.out.println("Username");
								String user = scn.nextLine();
								System.out.println("Password");
								String pass = scn.nextLine();
								
								String call = "CALL managerPackage.createEmployee(?,?,?,?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setString(1, name);
								cs.setString(2, user);
								cs.setString(3, manager.equals("y") ? "1" : "0");
								cs.setString(4, pass);
								
								cs.execute();

							} else if (response.equalsIgnoreCase("editemp")) {
								System.out.println("Employee's username");
								String user = scn.nextLine();
								
								System.out.println("New name");
								String name = scn.nextLine();
								System.out.println("Is manager (y/n)");
								String manager = scn.nextLine();
								System.out.println("New username");
								String newuser = scn.nextLine();
								System.out.println("New password");
								String pass = scn.nextLine();
								
								String call = "CALL managerPackage.modifyEmployee(?,?,?,?,?)";
								CallableStatement cs = c.prepareCall(call);
								
								cs.setInt(1, getId(user, "employee", "username"));
								cs.setString(2, newuser);
								cs.setString(3, name);
								cs.setString(4, manager.equals("y") ? "1" : "0");
								cs.setString(5, pass);
								
								cs.execute();
							} else if (response.equalsIgnoreCase("disableemp")) {
								System.out.println("Employee's username");
								String user = scn.nextLine();

								String call = "CALL managerPackage.disableEmployee(?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, getId(user, "employee", "username"));
								
								cs.execute();
							} else if (response.equalsIgnoreCase("enableemp")) {
								System.out.println("Employee's username");
								String user = scn.nextLine();

								String call = "CALL managerPackage.enableEmployee(?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, getId(user, "employee", "username"));
								
								cs.execute();

							} else if (response.equalsIgnoreCase("createroom")) {
								System.out.println("Room number");
								String num = scn.nextLine();
								System.out.println("Number of beds");
								int beds = Integer.parseInt(scn.nextLine());
								System.out.println("Specialization");
								String spec = scn.nextLine();
								System.out.println("Daily rate");
								double rate = Double.parseDouble(scn.nextLine());

								String call = "CALL managerPackage.createRoom(?,?,?,?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, beds);
								cs.setString(2, num);
								cs.setString(3, spec);
								cs.setDouble(4, rate);
								
								cs.execute();
							} else if (response.equalsIgnoreCase("setrate")) {
								System.out.println("Specialization");
								String spec = scn.nextLine();
								System.out.println("Daily rate");
								double rate = Double.parseDouble(scn.nextLine());
								
								String call = "CALL managerPackage.setRate(?,?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setString(1, spec);
								cs.setDouble(2, rate);
								
								cs.execute();
							} else if (response.equalsIgnoreCase("guests")) {
								String query = "SELECT * FROM guests";
								PreparedStatement ps = c.prepareStatement(query);

								ResultSet rs = ps.executeQuery();
								while(rs.next()) {
									System.out.println(rs.getDate("startdate") + " to "+rs.getDate("enddate") + " for "+rs.getString("name") +" in room "+rs.getString("roomnumber"));
								}
							} else if (response.equalsIgnoreCase("authorize")) {
								System.out.println("Username");
								String user = scn.nextLine();
								
								String call = "CALL managerPackage.authorizePayment(?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, getId(user, "guest", "username"));
								
								cs.execute();
							} else if (response.equalsIgnoreCase("deauthorize")) {
								System.out.println("Username");
								String user = scn.nextLine();
								
								String call = "CALL managerPackage.deauthorizePayment(?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, getId(user, "guest", "username"));
								
								cs.execute();
							} else if (response.equalsIgnoreCase("enable")) {
								System.out.println("Username");
								String user = scn.nextLine();
								
								String call = "CALL managerPackage.enableGuest(?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, getId(user, "guest", "username"));
								
								cs.execute();

							} else if (response.equalsIgnoreCase("disable")) {
								System.out.println("Username");
								String user = scn.nextLine();

								String call = "CALL managerPackage.disableGuest(?)";
								CallableStatement cs = c.prepareCall(call);
								cs.setInt(1, getId(user, "guest", "username"));
								
								cs.execute();

							} else if (response.equalsIgnoreCase("pass")) {
								System.out.println("New password");
								String pass =scn.nextLine();

								String call = "call frontdeskPackage.passchange(?,?)";
								CallableStatement stmt = c.prepareCall(call);
								stmt.setInt(1, getId(username, "employee", "username"));
								stmt.setString(2, pass);

								stmt.execute();

							} else {
								System.out.println("Invalid operation");
							}
						}
					} catch (ParseException e) {
						System.out.println("Invalid date");
					} catch(NumberFormatException e) {
						System.out.println("Not a valid number");
					}
					catch (SQLException e) {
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
						case 20004:
							System.out.println("Invalid input");
							break;
						case 19999:
							System.out.println("Not unique");
							break;
						case 19998:
							System.out.println("No permission");
							break;
						default:
							e.printStackTrace();
							System.out.println("Invalid input " + e.getErrorCode() + "\n" + e.getMessage());
						}
					}
					catch (Exception e) {
						System.out.println("There was a problem with your input");
					}

				}
			}
		} catch (SQLException e) {
		}

	}

	public static int getId(String username, String table, String field) {
		String guestIdQuery = "select " + table + "id from " + table + " g WHERE g." + field + "= ?";
		PreparedStatement guestidPS;
		try {
			guestidPS = c.prepareStatement(guestIdQuery);
			guestidPS.setString(1, username);
			ResultSet guestIdR = guestidPS.executeQuery();

			if(!guestIdR.next()) return -1;
			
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
			System.out.println("error logging in");
			return false;
		}
	}
}
