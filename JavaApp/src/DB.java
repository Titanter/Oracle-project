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
import java.util.Arrays;
import java.util.Scanner;

import javax.crypto.SecretKey;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public class DB {
	private static Connection c;
	private static Scanner scn = new Scanner(System.in);
	///*
	
	private static Connection getConnection() throws SQLException{
		Connection c = DriverManager.getConnection("jdbc:oracle:thin:@198.168.52.73:1522/pdborad12c.dawsoncollege.qc.ca","A1742811","Password");
		System.out.println("Connected");
		return c;
	}
	
	public static void main(String[] args) {
		try {
			boolean loop = true;
			while(loop) {Connection c = getConnection();
			System.out.println("Guest(g), employee(e), or manager(m)?");
			String appType = scn.nextLine();
			if(!(appType.equalsIgnoreCase("g") || appType.equalsIgnoreCase("e") || appType.equalsIgnoreCase("m"))) continue;
			
			System.out.println("Password:");
			String username = scn.nextLine();
			System.out.println("Username");
			String password = scn.nextLine();
			
			if(appType.equalsIgnoreCase("guest")){
				System.out.println("view rooms(rooms) || make reservation(res) || add to waitlist(wait) || "
						+ "view reservations(viewres) || view previous stays(stays) || cancel reservation (cancel) || "
						+ "modify password(pass) || deactive account (deac)");
				String response = scn.nextLine();
				switch(response.toLowerCase()) {
				case "rooms":
					
					break;
				case "res":
					
					break;
				case "wait":
					
					break;
				case "viewres":
					
					break;
				case "stays":
					
					break;
				case "cancel":
					
					break;
				case "pass":
					
					break;
				case "deac":
					
					break;
				}
				
			} else if(appType.equalsIgnoreCase("employee")){
				System.out.println("");
				
			} else if(appType.equalsIgnoreCase("manager")){
				System.out.println("");
				
			}
			}
			

		} catch (SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
	}
	
	//Guest
	//•	They shall be able to review the rooms and prices available on dates that they select.
	public void viewRooms(Date date) {
		String query = "select * from room r"
				+ "where";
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
			addUser.setString(1,name);
			addUser.setString(2,email);
			addUser.setString(3,phone);
			addUser.setString(4,address);
			addUser.setString(5,username);
			addUser.setString(6,salt);
			addUser.setBytes(7,this.hash(pass, salt));
			
			addUser.executeUpdate();
		} catch (SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}

	}
	
	public void newEmployee(String name, boolean manager) {
		
	}
	
	public void newRoom(String roomnumber,int bed,String specialization,String dailyRate) {
		
	}
	
	public void newReservation(String guestid,String roomid, Date startDate, Date endDate) {
		
	}
	
	public void newRating(String guestid,String roomid, int score, Date dateMade, String userComment) {
		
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
	
	//Front desk

	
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
	
	//Manager
	
	//Reports
	
	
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
		String salt = new BigInteger(130,random).toString(32);
		return salt;
	}
	
	private byte[] hash(String password, String salt) {
		try {
		      SecretKeyFactory skf = SecretKeyFactory.getInstance( "PBKDF2WithHmacSHA512" );
		      PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt.getBytes(), 1024, 256);

		      SecretKey key = skf.generateSecret(spec);
		      byte[] hash = key.getEncoded();
		      return hash;
		    } catch( NoSuchAlgorithmException | InvalidKeySpecException e ) {
		      throw new RuntimeException( e );
		    }
		  
	}
}
