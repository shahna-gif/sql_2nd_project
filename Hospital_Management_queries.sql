CREATE DATABASE hospital_management_project;
USE hospital_management_project;

#phase 1 table creation and import data

#creating pateint table
CREATE TABLE patients (
    patient_id VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    date_of_birth DATE,
    contact_number VARCHAR(20),
    address VARCHAR(255),
    registration_date DATE,
    insurance_provider VARCHAR(100),
    insurance_number VARCHAR(30),
    email VARCHAR(100)
);
SELECT COUNT(*) FROM patients;

#creating second table docters
CREATE TABLE doctors (
    doctor_id VARCHAR(10) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(100),
    phone_number VARCHAR(20),
    years_experience INT,
    hospital_branch VARCHAR(100),
    email VARCHAR(100)
);
SELECT COUNT(*) FROM doctors;

#creating appoinment table

CREATE TABLE appointments (
    appointment_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    doctor_id VARCHAR(10),
    appointment_date DATE,
    appointment_time TIME,
    reason_for_visit VARCHAR(255),
    status VARCHAR(50)
);
SELECT COUNT(*) FROM appointments;

#creating treatment table
CREATE TABLE treatments (
    treatment_id VARCHAR(10) PRIMARY KEY,
    appointment_id VARCHAR(10),
    treatment_type VARCHAR(100),
    description TEXT,
    cost DECIMAL(10,2),
    treatment_date DATE
);
SELECT COUNT(*) FROM treatments;

#cretaing billing table
CREATE TABLE billing (
    bill_id VARCHAR(10) PRIMARY KEY,
    patient_id VARCHAR(10),
    treatment_id VARCHAR(10),
    bill_date DATE,
    amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    payment_status VARCHAR(50)
);

SELECT COUNT(*) FROM billing;


#phase 2 - data exploration

#1-check all table structure
DESCRIBE patients;

DESCRIBE doctors;

DESCRIBE appointments;

DESCRIBE treatments;

DESCRIBE billing;

#2-preview tables
SELECT * FROM patients LIMIT 10;

SELECT * FROM doctors LIMIT 10;

SELECT * FROM appointments LIMIT 10;

SELECT * FROM treatments LIMIT 10;

SELECT * FROM billing LIMIT 10;

#find minimum,maximum,average values
#1-doctors experience
SELECT
MIN(years_experience) AS minimum_experience,
MAX(years_experience) AS maximum_experience,
AVG(years_experience) AS average_experience
FROM doctors;

#2-treatment cost
SELECT
MIN(cost) AS minimum_cost,
MAX(cost) AS maximum_cost,
AVG(cost) AS average_cost
FROM treatments;

#3-billing amount
SELECT
MIN(amount) AS minimum_amount,
MAX(amount) AS maximum_amount,
AVG(amount) AS average_amount
FROM billing;

#4-count distinct values
#patients gender
SELECT gender, COUNT(*)
FROM patients
GROUP BY gender;

#doctors count in different specialization
SELECT specialization, COUNT(*)
FROM doctors
GROUP BY specialization
ORDER BY COUNT(*) DESC;

SELECT status, COUNT(*)
FROM appointments
GROUP BY status;

#identifying primary key and foreign key
SELECT a.patient_id
FROM appointments a
LEFT JOIN patients p
ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL;

#all apoinment pateints have matching records

#check appoinment doctor relationship
SELECT a.doctor_id
FROM appointments a
LEFT JOIN doctors d
ON a.doctor_id = d.doctor_id
WHERE d.doctor_id IS NULL;

#check treatment appoin,ent relationship
SELECT t.appointment_id
FROM treatments t
LEFT JOIN appointments a
ON t.appointment_id = a.appointment_id
WHERE a.appointment_id IS NULL;

#check billing treatment 
SELECT b.treatment_id
FROM billing b
LEFT JOIN treatments t
ON b.treatment_id = t.treatment_id
WHERE t.treatment_id IS NULL;

#billing patients
SELECT b.patient_id
FROM billing b
LEFT JOIN patients p
ON b.patient_id = p.patient_id
WHERE p.patient_id IS NULL;

# phase 3 - data cleaning

SELECT * FROM patients
WHERE patient_id IS NULL;

#check patient details missing
SELECT COUNT(*) AS missing_records
FROM patients
WHERE first_name IS NULL
   OR last_name IS NULL
   OR gender IS NULL
   OR date_of_birth IS NULL
   OR contact_number IS NULL
   OR address IS NULL
   OR registration_date IS NULL
   OR email IS NULL;
   
   #duplictae patient ids
   SELECT patient_id, COUNT(*) AS total
FROM patients
GROUP BY patient_id
HAVING COUNT(*) > 1;

#doctors table missing values
SELECT COUNT(*) AS missing_records
FROM doctors
WHERE first_name IS NULL
   OR last_name IS NULL
   OR specialization IS NULL
   OR phone_number IS NULL
   OR years_experience IS NULL
   OR hospital_branch IS NULL
   OR email IS NULL;
   
   #duplicates
   SELECT doctor_id, COUNT(*) AS total
FROM doctors
GROUP BY doctor_id
HAVING COUNT(*) > 1;

#appoinment table missing values
SELECT COUNT(*) AS missing_records
FROM appointments
WHERE patient_id IS NULL
   OR doctor_id IS NULL
   OR appointment_date IS NULL
   OR appointment_time IS NULL
   OR reason_for_visit IS NULL
   OR status IS NULL;
   
   #duplictes
  SELECT appointment_id, COUNT(*) AS total
FROM appointments
GROUP BY appointment_id
HAVING COUNT(*) > 1;

#missing values in treatment table
SELECT COUNT(*) AS missing_records
FROM treatments
WHERE appointment_id IS NULL
   OR treatment_type IS NULL
   OR description IS NULL
   OR cost IS NULL
   OR treatment_date IS NULL;
   
   #check duplicates 
   SELECT treatment_id, COUNT(*) AS total
FROM treatments
GROUP BY treatment_id
HAVING COUNT(*) > 1;

#missing values in billing table
SELECT COUNT(*) AS missing_records
FROM billing
WHERE patient_id IS NULL
   OR treatment_id IS NULL
   OR bill_date IS NULL
   OR amount IS NULL
   OR payment_method IS NULL
   OR payment_status IS NULL;
   
   #duplictes
   SELECT bill_id, COUNT(*) AS total
FROM billing
GROUP BY bill_id
HAVING COUNT(*) > 1;

#check negative or invalid treatments
SELECT *
FROM treatments
WHERE cost < 0;

#check 0 treatment cost
SELECT *
FROM treatments
WHERE cost = 0;

#check negative billing amount
SELECT *
FROM billing
WHERE amount < 0;

#check zero billing amounty
SELECT *
FROM billing
WHERE amount = 0;

#check duplicate patient record
SELECT first_name, last_name, date_of_birth, COUNT(*) AS total
FROM patients
GROUP BY first_name, last_name, date_of_birth
HAVING COUNT(*) > 1;

#check duplicate doctor details
SELECT first_name, last_name, specialization, COUNT(*) AS total
FROM doctors
GROUP BY first_name, last_name, specialization
HAVING COUNT(*) > 1;

#check invalid appoinment dates
SELECT *
FROM appointments
WHERE appointment_date IS NULL
   OR appointment_date > CURDATE();
   
   #check invalid treatment dates
   SELECT *
FROM treatments
WHERE treatment_date IS NULL
   OR treatment_date > CURDATE();
   
   #check invalide billing date
   SELECT *
FROM billing
WHERE bill_date IS NULL
   OR bill_date > CURDATE();
   
#phase 4 - table relationship and joins
#1-inner join(patients + appoinments)
SELECT
    p.patient_id,
    p.first_name,
    p.last_name,
    a.appointment_id,
    a.appointment_date,
    a.status
FROM patients p
INNER JOIN appointments a
ON p.patient_id = a.patient_id
LIMIT 10;

#inner join(doctors + appointments)
SELECT
    d.doctor_id,
    d.first_name,
    d.last_name,
    d.specialization,
    a.appointment_id,
    a.appointment_date,
    a.status
FROM doctors d
INNER JOIN appointments a
ON d.doctor_id = a.doctor_id
LIMIT 10;

#inner join(appoinment + treatment)
SELECT
    a.appointment_id,
    a.appointment_date,
    a.status,
    t.treatment_id,
    t.treatment_type,
    t.cost
FROM appointments a
INNER JOIN treatments t
ON a.appointment_id = t.appointment_id
LIMIT 10;

#inner join(treatment + billing)
SELECT
    t.treatment_id,
    t.treatment_type,
    t.cost,
    b.bill_id,
    b.amount,
    b.payment_method,
    b.payment_status
FROM treatments t
INNER JOIN billing b
ON t.treatment_id = b.treatment_id
LIMIT 10;

#three table join
#combine patients +appoinments + doctors
SELECT
    p.patient_id,
    p.first_name AS patient_name,
    a.appointment_id,
    a.appointment_date,
    d.doctor_id,
    d.first_name AS doctor_name,
    d.specialization
FROM patients p
INNER JOIN appointments a
    ON p.patient_id = a.patient_id
INNER JOIN doctors d
    ON a.doctor_id = d.doctor_id
LIMIT 10;

#left join (patients + appointments)
SELECT
    p.patient_id,
    p.first_name,
    p.last_name,
    a.appointment_id,
    a.appointment_date,
    a.status
FROM patients p
LEFT JOIN appointments a
ON p.patient_id = a.patient_id;

#three table join (appoinments + treatments + billing )
SELECT
    a.appointment_id,
    a.appointment_date,
    t.treatment_type,
    t.cost,
    b.bill_id,
    b.amount,
    b.payment_status
FROM appointments a
INNER JOIN treatments t
    ON a.appointment_id = t.appointment_id
INNER JOIN billing b
    ON t.treatment_id = b.treatment_id
LIMIT 10;

#user defined fuctions
#1-calculate the treatment cost after adding 5% tax
DELIMITER //

CREATE FUNCTION Calculate_Treatment_Total(cost DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN cost + (cost * 0.05);
END //

DELIMITER ;

#its shows orginal cost 5% tax cost
SELECT
    cost,
    Calculate_Treatment_Total(cost) AS total_with_tax
FROM treatments
LIMIT 10;

#2get patient full name
DELIMITER //

CREATE FUNCTION Get_Patient_Full_Name(
    first_name VARCHAR(50),
    last_name VARCHAR(50)
)
RETURNS VARCHAR(101)
DETERMINISTIC
BEGIN
    RETURN CONCAT(first_name, ' ', last_name);
END //

DELIMITER ;

#combining first name and last name 
SELECT
    patient_id,
    Get_Patient_Full_Name(first_name, last_name) AS full_name
FROM patients
LIMIT 10;

#stored proceedures
#create procedure to view patient details
DELIMITER //

CREATE PROCEDURE Get_All_Patients()
BEGIN
    SELECT * FROM patients;
END //

DELIMITER ;

#this procedure retrieves all patients records whenever you call it
CALL Get_All_Patients();

#create stored procedure to view appoinment by status
DELIMITER //

CREATE PROCEDURE Get_Appointments_By_Status(
    IN appointment_status VARCHAR(50)
)
BEGIN
    SELECT *
    FROM appointments
    WHERE status = appointment_status;
END //

DELIMITER ;

#test the procedure
CALL Get_Appointments_By_Status('Completed');

#phase - 7 -SQL analytical questions
#1-which doctors handle the highest number of appoinments

SELECT
    d.doctor_id,
    d.first_name,
    d.last_name,
    d.specialization,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors d
INNER JOIN appointments a
ON d.doctor_id = a.doctor_id
GROUP BY
    d.doctor_id,
    d.first_name,
    d.last_name,
    d.specialization
ORDER BY total_appointments DESC;

#2-what is the total revenue generated from each treatment type

SELECT
    t.treatment_type,
    SUM(b.amount) AS total_revenue
FROM treatments t
INNER JOIN billing b
ON t.treatment_id = b.treatment_id
GROUP BY t.treatment_type
ORDER BY total_revenue DESC;

#3-what is the total revenue by payment method

SELECT
    payment_method,
    SUM(amount) AS total_revenue,
    COUNT(bill_id) AS total_bills
FROM billing
GROUP BY payment_method
ORDER BY total_revenue DESC;

#4-what is the appoinment count by status

SELECT
    status,
    COUNT(appointment_id) AS total_appointments
FROM appointments
GROUP BY status
ORDER BY total_appointments DESC;

#5- who are the top 10 patients by total billing amount

SELECT
    p.patient_id,
    p.first_name,
    p.last_name,
    SUM(b.amount) AS total_billing
FROM patients p
INNER JOIN billing b
ON p.patient_id = b.patient_id
GROUP BY
    p.patient_id,
    p.first_name,
    p.last_name
ORDER BY total_billing DESC
LIMIT 10;

#6-what is the vaerage treatment cost for each treatment type

SELECT
    treatment_type,
    COUNT(treatment_id) AS total_treatments,
    AVG(cost) AS average_cost
FROM treatments
GROUP BY treatment_type
ORDER BY average_cost DESC;

#counts of tables
SELECT
    (SELECT COUNT(*) FROM patients) AS total_patients,
    (SELECT COUNT(*) FROM doctors) AS total_doctors,
    (SELECT COUNT(*) FROM appointments) AS total_appointments,
    (SELECT COUNT(*) FROM treatments) AS total_treatments,
    (SELECT COUNT(*) FROM billing) AS total_bills;
    
    #adding the first foreing key
    ALTER TABLE appointments
ADD CONSTRAINT fk_appointments_patients
FOREIGN KEY (patient_id)
REFERENCES patients(patient_id);

#second foreign key adding
ALTER TABLE appointments
ADD CONSTRAINT fk_appointments_doctors
FOREIGN KEY (doctor_id)
REFERENCES doctors(doctor_id);

#third foreign key adding (connect appoinments with treatments)
ALTER TABLE treatments
ADD CONSTRAINT fk_treatments_appointments
FOREIGN KEY (appointment_id)
REFERENCES appointments(appointment_id);

#adding fourth foreign key (connect treatments and billing)
ALTER TABLE billing
ADD CONSTRAINT fk_billing_treatments
FOREIGN KEY (treatment_id)
REFERENCES treatments(treatment_id);

#adding fifth foreign key (connect patients with billing)
ALTER TABLE billing
ADD CONSTRAINT fk_billing_patients
FOREIGN KEY (patient_id)
REFERENCES patients(patient_id);

#verify all foreign key
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'hospital_management_project'
AND REFERENCED_TABLE_NAME IS NOT NULL;