/*import java.awt.EventQueue;

import javax.swing.JFrame;
import javax.swing.JTabbedPane;
import java.awt.BorderLayout;
import javax.swing.JPanel;
import javax.swing.JLabel;
import javax.swing.JTextField;
import javax.swing.JButton;
import java.awt.event.ActionListener;
import java.awt.event.ActionEvent;

public class GUI {

	private JFrame frame;
	private final JTabbedPane tabbedPane = new JTabbedPane(JTabbedPane.TOP);
	private JTextField txtUsernameGuest;
	private JTextField txtPasswordGuest;
	private JTextField usernameEmployee;
	private JTextField passwordEmployee;
	private JTextField txtNameGuest;
	private JTextField txtEmailGuest;
	private JTextField txtPhoneGuest;
	private JTextField txtAddressGuest;

	private boolean guestLoggedIn = false;
	private JTextField txtReservationdate;
	private JTextField txtCancelreservationdate;
	private JTextField txtGuestnewpassword;
	/**
	 * Launch the application.
	 *//*
	public static void main(String[] args) {
		EventQueue.invokeLater(new Runnable() {
			public void run() {
				try {
					GUI window = new GUI();
					window.frame.setVisible(true);
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
		});
	}

	/**
	 * Create the application.
	 *//*
	public GUI() {
		initialize();
	}

	/**
	 * Initialize the contents of the frame.
	 *//*
	private void initialize() {
		frame = new JFrame();
		frame.setBounds(100, 100, 724, 515);
		frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
		frame.getContentPane().add(tabbedPane, BorderLayout.CENTER);
		
		JPanel guest = new JPanel();
		tabbedPane.addTab("Guest", null, guest, null);
		guest.setLayout(null);
		
		JPanel panelGuestLogin = new JPanel();
		panelGuestLogin.setBounds(0, 0, 210, 100);
		guest.add(panelGuestLogin);
		panelGuestLogin.setLayout(null);
		
		JLabel lbGuestlLogin = new JLabel("Login");
		lbGuestlLogin.setBounds(10, 11, 46, 14);
		panelGuestLogin.add(lbGuestlLogin);
		
		JLabel lblGuestUsername = new JLabel("Username");
		lblGuestUsername.setBounds(10, 26, 70, 14);
		panelGuestLogin.add(lblGuestUsername);
		
		JLabel lblGuestPassword = new JLabel("Password");
		lblGuestPassword.setBounds(10, 42, 70, 14);
		panelGuestLogin.add(lblGuestPassword);
		
		txtUsernameGuest = new JTextField();
		txtUsernameGuest.setBounds(70, 26, 125, 14);
		panelGuestLogin.add(txtUsernameGuest);
		txtUsernameGuest.setColumns(10);
		
		txtPasswordGuest = new JTextField();
		txtPasswordGuest.setColumns(10);
		txtPasswordGuest.setBounds(70, 42, 125, 14);
		panelGuestLogin.add(txtPasswordGuest);
		
		JButton btnLoginGuest = new JButton("Login");
		btnLoginGuest.addActionListener(new ActionListener() {
			public void actionPerformed(ActionEvent arg0) {
			}
		});
		btnLoginGuest.setBounds(10, 66, 89, 23);
		panelGuestLogin.add(btnLoginGuest);
		
		JPanel panelGuestRegister = new JPanel();
		panelGuestRegister.setBounds(210, 0, 210, 100);
		guest.add(panelGuestRegister);
		panelGuestRegister.setLayout(null);
		
		JLabel lblNameGuest = new JLabel("Name");
		lblNameGuest.setBounds(10, 0, 70, 14);
		panelGuestRegister.add(lblNameGuest);
		
		txtNameGuest = new JTextField();
		txtNameGuest.setColumns(10);
		txtNameGuest.setBounds(70, 0, 125, 14);
		panelGuestRegister.add(txtNameGuest);
		
		JLabel lblEmailGuest = new JLabel("Email");
		lblEmailGuest.setBounds(10, 14, 70, 14);
		panelGuestRegister.add(lblEmailGuest);
		
		txtEmailGuest = new JTextField();
		txtEmailGuest.setColumns(10);
		txtEmailGuest.setBounds(70, 14, 125, 14);
		panelGuestRegister.add(txtEmailGuest);
		
		JLabel lblPhoneGuest = new JLabel("Phone");
		lblPhoneGuest.setBounds(10, 28, 70, 14);
		panelGuestRegister.add(lblPhoneGuest);
		
		txtPhoneGuest = new JTextField();
		txtPhoneGuest.setColumns(10);
		txtPhoneGuest.setBounds(70, 28, 125, 14);
		panelGuestRegister.add(txtPhoneGuest);
		
		JLabel lblAddressGuest = new JLabel("Address");
		lblAddressGuest.setBounds(10, 42, 70, 14);
		panelGuestRegister.add(lblAddressGuest);
		
		txtAddressGuest = new JTextField();
		txtAddressGuest.setColumns(10);
		txtAddressGuest.setBounds(70, 42, 125, 14);
		panelGuestRegister.add(txtAddressGuest);
		
		JButton btnRegisterguest = new JButton("Register");
		btnRegisterguest.addActionListener(new ActionListener() {
			public void actionPerformed(ActionEvent e) {
			}
		});
		btnRegisterguest.setBounds(10, 66, 89, 23);
		panelGuestRegister.add(btnRegisterguest);
		
		JPanel panel = new JPanel();
		panel.setBounds(0, 99, 425, 239);
		guest.add(panel);
		panel.setLayout(null);
		
		JButton btnViewrooms = new JButton("View Rooms");
		btnViewrooms.setBounds(10, 11, 95, 23);
		panel.add(btnViewrooms);
		
		txtReservationdate = new JTextField();
		txtReservationdate.setBounds(11, 45, 86, 20);
		panel.add(txtReservationdate);
		txtReservationdate.setColumns(10);
		
		JButton btnMakereservation = new JButton("Make reservation");
		btnMakereservation.setBounds(107, 44, 135, 23);
		panel.add(btnMakereservation);
		
		JButton btnAddtowaitlist = new JButton("Add to waitlist");
		btnAddtowaitlist.setBounds(107, 78, 135, 23);
		panel.add(btnAddtowaitlist);
		
		JButton btnViewreservations = new JButton("View reservations");
		btnViewreservations.setBounds(107, 11, 135, 23);
		panel.add(btnViewreservations);
		
		JButton btnViewprevstays = new JButton("View previous stays");
		btnViewprevstays.setBounds(252, 11, 135, 23);
		panel.add(btnViewprevstays);
		
		txtCancelreservationdate = new JTextField();
		txtCancelreservationdate.setBounds(10, 112, 86, 20);
		panel.add(txtCancelreservationdate);
		txtCancelreservationdate.setColumns(10);
		
		JButton btnCancelreservation = new JButton("Cancel reservation");
		btnCancelreservation.setBounds(107, 112, 135, 23);
		panel.add(btnCancelreservation);
		
		txtGuestnewpassword = new JTextField();
		txtGuestnewpassword.setBounds(11, 143, 86, 20);
		panel.add(txtGuestnewpassword);
		txtGuestnewpassword.setColumns(10);
		
		JButton btnGuestchangepassword = new JButton("Change Password");
		btnGuestchangepassword.setBounds(107, 142, 135, 23);
		panel.add(btnGuestchangepassword);
		
		JButton btnDeactivateguest = new JButton("Deactivate account");
		btnDeactivateguest.setBounds(10, 174, 232, 23);
		panel.add(btnDeactivateguest);
		
		
		
		JPanel employee = new JPanel();
		tabbedPane.addTab("Employee", null, employee, null);
		employee.setLayout(null);
		
		JLabel labelEmployeeLogin = new JLabel("Login");
		labelEmployeeLogin.setBounds(10, 11, 46, 14);
		employee.add(labelEmployeeLogin);
		
		JLabel labelEmployeeUsername = new JLabel("Username");
		labelEmployeeUsername.setBounds(10, 26, 70, 14);
		employee.add(labelEmployeeUsername);
		
		JLabel labelEmployeePassword = new JLabel("Password");
		labelEmployeePassword.setBounds(10, 42, 70, 14);
		employee.add(labelEmployeePassword);
		
		usernameEmployee = new JTextField();
		usernameEmployee.setColumns(10);
		usernameEmployee.setBounds(70, 26, 125, 14);
		employee.add(usernameEmployee);
		
		passwordEmployee = new JTextField();
		passwordEmployee.setColumns(10);
		passwordEmployee.setBounds(70, 42, 125, 14);
		employee.add(passwordEmployee);
		
		JPanel manager = new JPanel();
		tabbedPane.addTab("Manager", null, manager, null);
		manager.setLayout(null);
	}
}
*/