-- Table Creation Statements
CREATE TABLE CLINIC (
    clinic_id NUMBER(5,0) PRIMARY KEY,
    clinic_name VARCHAR2(50) NOT NULL,
    CONSTRAINT uk_clinic_name UNIQUE (clinic_name)
);

CREATE TABLE WARD (
    ward_id NUMBER(5,0) PRIMARY KEY,
    ward_number NUMBER(5,0) NOT NULL,
    clinic_id NUMBER(5,0) NOT NULL,
    CONSTRAINT fk_ward_clinic FOREIGN KEY (clinic_id)
        REFERENCES CLINIC (clinic_id),
    CONSTRAINT uk_ward_number UNIQUE (ward_number, clinic_id)
);

CREATE TABLE NURSE (
    nurse_id NUMBER(5,0) PRIMARY KEY,
    fname VARCHAR2(30) NOT NULL,
    lname VARCHAR2(30) NOT NULL,
    ssn VARCHAR2(10) NOT NULL,
    date_of_birth DATE NOT NULL,
    address VARCHAR2(100),
    phone VARCHAR2(15),
    is_supervisor CHAR(1) NOT NULL,
    ward_id NUMBER(5,0) NOT NULL,
    CONSTRAINT fk_nurse_ward FOREIGN KEY (ward_id)
        REFERENCES WARD (ward_id),
    CONSTRAINT uk_nurse_ssn UNIQUE (ssn)
);

CREATE TABLE DOCTOR (
    doctor_id NUMBER(6,0) PRIMARY KEY,
    specialty VARCHAR2(30) NOT NULL,
    fname VARCHAR2(30) NOT NULL,
    lname VARCHAR2(30) NOT NULL,
    ssn VARCHAR2(10) NOT NULL,
    address VARCHAR2(100),
    phone VARCHAR2(15),
    clinic_id NUMBER(5,0) NOT NULL,
    CONSTRAINT fk_doctor_clinic FOREIGN KEY (clinic_id)
        REFERENCES CLINIC (clinic_id),
    CONSTRAINT uk_doctor_ssn UNIQUE (ssn)
);

CREATE TABLE PATIENT (
    patient_id NUMBER(6,0) PRIMARY KEY,
    ssn VARCHAR2(10) NOT NULL,
    fname VARCHAR2(30) NOT NULL,
    lname VARCHAR2(30) NOT NULL,
    address VARCHAR2(100),
    phone VARCHAR2(15),
    date_of_admission DATE NOT NULL,
    date_of_release DATE,
    doctor_id NUMBER(6,0) NOT NULL,
    CONSTRAINT fk_patient_doctor FOREIGN KEY (doctor_id)
        REFERENCES DOCTOR (doctor_id),
    CONSTRAINT uk_patient_ssn UNIQUE (ssn)
);

CREATE TABLE PRESCRIPTION (
    prescription_id NUMBER(6,0) PRIMARY KEY,
    patient_id NUMBER(6,0) NOT NULL,
    CONSTRAINT fk_prescription_patient FOREIGN KEY (patient_id)
        REFERENCES PATIENT (patient_id)
);

CREATE TABLE MEDICINE (
    medicine_id NUMBER(6,0) PRIMARY KEY,
    medicine_name VARCHAR2(50) NOT NULL,
    recommended_dose VARCHAR2(50),
    CONSTRAINT uk_medicine_name UNIQUE (medicine_name)
);

CREATE TABLE PRESCRIPTION_MEDICINE (
    prescription_id NUMBER(6,0) NOT NULL,
    medicine_id NUMBER(6,0) NOT NULL,
    quantity NUMBER(5,0) NOT NULL,
    daily_dosage VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_pres_med PRIMARY KEY (prescription_id, medicine_id),
    CONSTRAINT fk_pres_med_pres FOREIGN KEY (prescription_id)
        REFERENCES PRESCRIPTION (prescription_id),
    CONSTRAINT fk_pres_med_med FOREIGN KEY (medicine_id)
        REFERENCES MEDICINE (medicine_id)
);

-- Data Insertion Statements
-- 1) CLINIC
INSERT INTO CLINIC (clinic_id, clinic_name)
VALUES (1, 'Cardiology');

INSERT INTO CLINIC (clinic_id, clinic_name)
VALUES (2, 'Orthopedics');


-- 2) WARD
INSERT INTO WARD (ward_id, ward_number, clinic_id)
VALUES (1, 101, 1);

INSERT INTO WARD (ward_id, ward_number, clinic_id)
VALUES (2, 102, 1);


-- 3) NURSE
INSERT INTO NURSE (nurse_id, fname, lname, ssn, date_of_birth, address, phone, is_supervisor, ward_id)
VALUES (1, 'Maria', 'Papadopoulou', '1234567890', TO_DATE('1985-04-10','YYYY-MM-DD'), 'Athens', '2100000000', 'Y', 1);

INSERT INTO NURSE (nurse_id, fname, lname, ssn, date_of_birth, address, phone, is_supervisor, ward_id)
VALUES (2, 'Kostas', 'Nikolaou', '0987654321', TO_DATE('1990-08-20','YYYY-MM-DD'), 'Athens', '2100000001', 'N', 2);


-- 4) DOCTOR
INSERT INTO DOCTOR (doctor_id, specialty, fname, lname, ssn, address, phone, clinic_id)
VALUES (1, 'Cardiology', 'George', 'Ioannidis', '1112223334', 'Athens', '2100000002', 1);

INSERT INTO DOCTOR (doctor_id, specialty, fname, lname, ssn, address, phone, clinic_id)
VALUES (2, 'Orthopedics', 'Eleni', 'Kostopoulou', '2223334445', 'Athens', '2100000003', 2);


-- 5) PATIENT
INSERT INTO PATIENT (patient_id, ssn, fname, lname, address, phone, date_of_admission, date_of_release, doctor_id)
VALUES (1, '3334445556', 'Nikos', 'Pappas', 'Athens', '2100000004', TO_DATE('2026-01-20','YYYY-MM-DD'), NULL, 1);

INSERT INTO PATIENT (patient_id, ssn, fname, lname, address, phone, date_of_admission, date_of_release, doctor_id)
VALUES (2, '4445556667', 'Anna', 'Georgiou', 'Athens', '2100000005', TO_DATE('2026-01-22','YYYY-MM-DD'), NULL, 2);


-- 6) PRESCRIPTION
INSERT INTO PRESCRIPTION (prescription_id, patient_id)
VALUES (1, 1);

INSERT INTO PRESCRIPTION (prescription_id, patient_id)
VALUES (2, 2);


-- 7) MEDICINE
INSERT INTO MEDICINE (medicine_id, medicine_name, recommended_dose)
VALUES (1, 'Ibuprofen', '400mg daily');

INSERT INTO MEDICINE (medicine_id, medicine_name, recommended_dose)
VALUES (2, 'Neomycin', '2 tablets daily');


-- 8) PRESCRIPTION_MEDICINE
INSERT INTO PRESCRIPTION_MEDICINE (prescription_id, medicine_id, quantity, daily_dosage)
VALUES (1, 1, 10, '400mg twice daily');

INSERT INTO PRESCRIPTION_MEDICINE (prescription_id, medicine_id, quantity, daily_dosage)
VALUES (2, 2, 5, '1 tablet daily');

-- Data Manipulation and Queries
-- Update and Rollback Example
UPDATE WARD
SET clinic_id = 2
WHERE ward_id = 1;

UPDATE MEDICINE
SET recommended_dose = '600mg'
WHERE medicine_id = 1;

ROLLBACK;

-- Delete and Select Example
INSERT INTO PATIENT (patient_id, ssn, fname, lname, address, phone, date_of_admission, date_of_release, doctor_id)
VALUES (3, '7890123456', 'Petros', 'Lambros', 'Thessaloniki', '2313333333', TO_DATE('2024-12-05','YYYY-MM-DD'), NULL, 1);

DELETE FROM PATIENT
WHERE patient_id = 3;

-- Select Queries
-- a) Retrieve all patients with their admission and release dates
SELECT
    patient_id,
    fname,
    lname,
    date_of_admission,
    date_of_release
FROM PATIENT;

-- b) List all doctors along with their specialties and contact information
SELECT
    p.patient_id,
    p.fname AS patient_fname,
    p.lname AS patient_lname,
    d.fname AS doctor_fname,
    d.lname AS doctor_lname,
    d.specialty
FROM PATIENT p
JOIN DOCTOR d
    ON p.doctor_id = d.doctor_id;

-- c) Count the number of wards in each clinic
SELECT
    c.clinic_name,
    COUNT(w.ward_id) AS total_wards
FROM CLINIC c
JOIN WARD w
    ON c.clinic_id = w.clinic_id
GROUP BY c.clinic_name;