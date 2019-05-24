--PACKAGE--
CREATE OR REPLACE FUNCTION managerLogin(username IN VARCHAR2, password IN VARCHAR2) RETURN BOOLEAN AS 
        Apassword VARCHAR2(30);
    BEGIN
        SELECT employee.password INTO Apassword FROM employee WHERE managerLogin.username=employee.username;
        dbms_output.put_line('HELLO' || Apassword);
        IF Apassword = password
        THEN
            dbms_output.put_line('true');
            RETURN TRUE;
        ELSE
            dbms_output.put_line('false');
            RETURN FALSE;
        END IF; 
    END; 
        --FIND username AND password in the employee table 
        /
        
DECLARE
    answer boolean;
BEGIN
    answer := managerLogin('user1', 'password');
    IF answer = true THEN
        dbms_output.put_line('true');
    ELSE
        dbms_output.put_line('false');
    END IF;
END;



        
        