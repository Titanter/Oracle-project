import java.math.BigInteger;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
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
				"jdbc:oracle:thin:@198.168.52.73:1522/pdborad12c.dawsoncollege.qc.ca", "A1742811", "Password");
		System.out.println("Connected");
		return c;
	}

	public static void main(String[] args) {
		try {
			boolean loop = true;
			while (loop) {
				Connection c = getConnection();
				System.out.println("Guest(g), employee(e), or manager(m)?");
				String appType = "g";// scn.nextLine();
				if (!(appType.equalsIgnoreCase("g") || appType.equalsIgnoreCase("e") || appType.equalsIgnoreCase("m")))
					continue;

				System.out.println("Password:");
				String username = "user1";// scn.nextLine();
				System.out.println("Username");
				String password = "user2";// scn.nextLine();

				SimpleDateFormat formattedDate = new SimpleDateFormat("dd-MM-yyyy");
				while (loop) {
					loop = false;
					if (appType.equalsIgnoreCase("g")) {
						String guestIdQuery = "select guestid from guest WHERE guest.username = username";
						PreparedStatement guestidPS = c.prepareStatement(guestIdQuery);
						ResultSet guestIdR = guestidPS.executeQuery();
						guestIdR.next();
						int guestId = guestIdR.getInt(1);
						System.out.println("view rooms(rooms) || make reservation(res) || add to waitlist(wait) || "
								+ "view reservations(viewres) || view previous stays(stays) || cancel reservation (cancel) || "
								+ "modify password(pass) || deactive account (deac) || (exit)");
						String response = "stays";// scn.nextLine();
						
						if (response.equalsIgnoreCase("exit"))
							break;
						else if(response.equalsIgnoreCase("rooms")) {
							System.out.println("Date (DD-MM-YYYY)");
							String dateRoom = "29-08-2012";// scn.nextLine();
							try {
								java.util.Date utilDate = formattedDate.parse(dateRoom);
								Date sqlDate = new Date(utilDate.getTime());
								String roomReservationJoin = "select unique roomnumber, dailyrate from reservation r JOIN room ro USING (roomid) WHERE ? > startdate AND ? < enddate";
								String roomQuery = "select unique roomnumber, dailyrate from room MINUS " + roomReservationJoin;
								PreparedStatement ps = c.prepareStatement(roomQuery);
								ps.setDate(1, sqlDate);
								ps.setDate(2, sqlDate);
								ResultSet rs = ps.executeQuery();
								while (rs.next()) {
									System.out.println(rs.getString(1) + " || $" + rs.getString(2));
								}
							} catch (ParseException e) {
								System.out.println("Invalid date");
							}
						} else if(response.equalsIgnoreCase("res")) {
							try {
								System.out.println("Room number");
								String roomNumber = scn.nextLine();
								
								System.out.println("Start date");
								String startDate = scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());
								
								System.out.println("End date");
								String endDate = scn.nextLine();
								java.util.Date utilDate2 = formattedDate.parse(endDate);
								Date sqlDate2 = new Date(utilDate.getTime());
								
								//TODO Call method
								
							} catch (ParseException e) {
								System.out.println("Invalid date");
							}/*
							catch (SQLException e) {
								System.out.println("Already reserved");
							}
							//*/
						} else if(response.equalsIgnoreCase("wait")) {
							try {
								System.out.println("Room number");
								String roomNumber = scn.nextLine();
								
								System.out.println("For date");
								String startDate = scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());
								
								//TODO call method
							} catch (ParseException e) {
								System.out.println("Invalid date");
							}
							
						} else if(response.equalsIgnoreCase("viewres")) {
							String query = "select roomnumber, startdate, enddate from reservation res JOIN room r USING (roomid) WHERE res.guestid = ?";
							PreparedStatement ps = c.prepareStatement(query);
							ps.setInt(1, guestId);
							ResultSet rs = ps.executeQuery();
							while(rs.next()) {
								System.out.println(rs.getString(1) + " || " +rs.getString(2) + "  TO  " +rs.getString(3));
							}
							
						} else if(response.equalsIgnoreCase("stays")) {
							String query = "select roomnumber, startdate, enddate from roomoccupancy ro JOIN room USING (roomid) WHERE ro.guestid = ? AND enddate IS NOT NULL";
							PreparedStatement ps = c.prepareStatement(query);
							ps.setInt(1, guestId);
							ResultSet rs = ps.executeQuery();
							while(rs.next()) {
								System.out.println(rs.getString(1) + " || " +rs.getString(2) + "  TO  " +rs.getString(3));
							}
							
						} else if(response.equalsIgnoreCase("cancel")) {
							try {
								System.out.println("For date");
								String startDate = scn.nextLine();
								java.util.Date utilDate;
								utilDate = formattedDate.parse(startDate);
								Date sqlDate = new Date(utilDate.getTime());
								
								//TODO call method
							} catch (ParseException e) {
								System.out.println("Invalid date");
							}
							
						} else if(response.equalsIgnoreCase("pass")) {
							System.out.println("New password");
							String pass = scn.nextLine();
							
							//TODO call method
							
						} else if(response.equalsIgnoreCase("deac")) {

							System.out.println("Are you sure? (y/n)");
							String confirm = scn.nextLine();
							if(confirm.equalsIgnoreCase("y")) {
								
							} else {
								System.out.println("Deactivation canceled");
							}							
						} else if(response.equalsIgnoreCase("exit")) {
							
						} 
						

					} else if (appType.equalsIgnoreCase("employee")) {
						String employeeIdQuery = "select employee from employee WHERE employee.username = username";
						PreparedStatement employeeidPS = c.prepareStatement(employeeIdQuery);
						ResultSet employeeIdR = employeeidPS.executeQuery();
						employeeIdR.next();
						int employeeId = employeeIdR.getInt(1);

					} else if (appType.equalsIgnoreCase("manager")) {
						System.out.println("");

					}
				}
			}

		} catch (SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}

	}

	// Guest
	// • They shall be able to review the rooms and prices available on dates that
	// they select.
	public void viewRooms(Date date) {
		String query = "select * from room r" + "where";
	}

	public void makeReservation() {

	}

	public void addSelfToWaitlist() {

	}

	public void viewReservations(String username) {
		String query = "select";
	}

	public void viewPreviousStays() {

	}

	public void cancelReservation() {

	}

	public void modifyPasswordGuest() {

	}

	public void deactiveAccount() {

	}

	public void newUser(String name, String email, String phone, String address, String username, String pass) {
		try {
			String stmt = "{CALL addUser(?,?,?,?,?,?,?)}";
			String salt = this.getSalt();

			PreparedStatement addUser = c.prepareStatement(stmt);
			addUser.setString(1, name);
			addUser.setString(2, email);
			addUser.setString(3, phone);
			addUser.setString(4, address);
			addUser.setString(5, username);
			addUser.setString(6, salt);
			addUser.setBytes(7, this.hash(pass, salt));

			addUser.executeUpdate();
		} catch (SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}

	}

	public void newEmployee(String name, boolean manager) {

	}

	public void newRoom(String roomnumber, int bed, String specialization, String dailyRate) {

	}

	public void newReservation(String guestid, String roomid, Date startDate, Date endDate) {

	}

	public void newRating(String guestid, String roomid, int score, Date dateMade, String userComment) {

	}

	public boolean userLogin(String user, String pass) {

		return false;
	}

	public boolean employeeLogin(String user, String pass) {
		return false;
	}

	public boolean managerLogin(String user, String pass) {
		return false;
	}

	// Front desk

	public void checkInGuest() {

	}

	public void modifyReservation() {

	}

	public void checkOutGuest() {

	}

	public void getBill() {

	}

	public void registerPayment() {

	}

	public void modifyPasswordEmployee() {

	}

	// Manager

	// Reports

	public void editRoom() {

	}

	public void editEmployee() {

	}

	public void disableEmployee() {

	}

	public void enableEmployee() {

	}

	public void approveUser() {

	}

	public void enableGuest() {

	}

	public void disableGuest() {

	}

	private String getSalt() {
		SecureRandom random = new SecureRandom();
		String salt = new BigInteger(130, random).toString(32);
		return salt;
	}

	private byte[] hash(String password, String salt) {
		try {
			SecretKeyFactory skf = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA512");
			PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt.getBytes(), 1024, 256);

			SecretKey key = skf.generateSecret(spec);
			byte[] hash = key.getEncoded();
			return hash;
		} catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
			throw new RuntimeException(e);
		}

	}
}
