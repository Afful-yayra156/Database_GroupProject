Drop database if exists Natembea;
create database Natembea;
use Natembea;

show databases;

create table Person(
	PersonID int primary key auto_increment,
	FName varchar(100),
	LName varchar(100),
	DOB date,
	Gender varchar(50),
	Address varchar(100),
	Contact int(10),
    EmergencyContact int(10),
	Email varchar(50),
	PersonRole varchar(30)
);


create table NatembeaStaff (
    NatembeaStaffID int primary key auto_increment,
    Specialty varchar(100),
    Fname varchar(50),
    Lname varchar(50),
    PhoneNumber int(10),
    Email varchar(50),
    LicenseNumber INT unique,
    StaffSchedule varchar(100)
);


create table Emergency(
EmergencyID int(8),
PersonID int,
foreign key(PersonID) references Person(PersonID),
EmergencyDate datetime,
EmergencyType text,
NatembeaStaffID int,
foreign key(NatembeaStaffID) references NatembeaStaff(NatembeaStaffID)
);


create table MedicalRecord(
	RecordID int primary key auto_increment,
	RecordPatientID int,
	foreign key (RecordPatientID) references Person(PersonID),
	VisitDate date,
	Symptoms text,
	FollowUp date,
	Notes text
);


create table Diagnosis(
	DiagnosisID int primary key auto_increment,
	DiagnosisDescript text
);


create table Medication(
	MedicationID int primary key auto_increment,
	MedDiagnosisID int,
	foreign key (MedDiagnosisID) references Diagnosis(DiagnosisID),
	MedName varchar(100),
	DescriptionMed text,
	Dosage varchar(100)
);


create table MedicalMedications(
MedicalMedicationID int primary key auto_increment,
MedicalRecordID int,
MedicationID int,
foreign key (MedicalRecordID) references MedicalRecord(RecordID),
foreign key (MedicationID) references Medication(MedicationID)
);



create table Specialists (
	SpecialistID int primary key,
	Speciality varchar(100) ,
	Fname varchar(50),
	Lname varchar(50),
	Email varchar(50),
	LicenseNumber INT unique,
	HospitalAffiliated varchar(100),
    SpecialistSchedule varchar(100)

);


create table Appointment(
	AppointmentID int primary key auto_increment,
	PersonID int,
	SpecialistID int,
	AppointmentDate  datetime,
	Reason text,
	AppointmentType varchar(100),
	foreign key (PersonID) references Person(PersonID),
	foreign key (SpecialistID) references Specialists(SpecialistID)
);


create table AppointmentIDs(
AppointmentID int primary key auto_increment,
NatembeaStaffID int,
SpecialistID int,
foreign key (NatembeaStaffID) references NatembeaStaff(NatembeaStaffID),
foreign key (SpecialistID) references Specialists(SpecialistID)

);


-- Create the Admission table
create table Admission (
	AdmissionID int primary key auto_increment,
	PersonID int,
	foreign key (PersonID) references Person(PersonID),
	AdmissionDate datetime,
	DischargeDate datetime,
	Ward varchar(100),
	BedNumber int
);


create table InPatient (
	InPatientID int primary key auto_increment,
	AppointmentID int,
	foreign key (AppointmentID) references Appointment(AppointmentID),
	AdmissionDate datetime,
	Ward varchar(100)
);


create table Outpatient (
	OutPatientID int primary key auto_increment,
	AppointmentID int,
	foreign key (AppointmentID) references Appointment(AppointmentID),
	VisitDate datetime
);



create table Referral (
	ReferralID int primary key auto_increment,
	AppointmentID int,
	foreign key (AppointmentID) references Appointment(AppointmentID),
	VisitDate datetime,
    ReferredHospital varchar(100),
    HospitalLocation VARCHAR(30),
    AdditionalRequirements text
);



create table SpecializedTreatment (
	SpecializedTreatmentID int primary key auto_increment,
	AppointmentID int,
	foreign key (AppointmentID) references Appointment(AppointmentID),
	TreatmentDescription text,
	TreatmentDate datetime

);


create table Inventory (
	ItemID int primary key auto_increment,
	MedicationID int,
	foreign key (MedicationID) references Medication(MedicationID),
	QtyAvailable int,
	StockDate date,
	Expiry date,
	Manufacturing date,
	supplier varchar(100)
);



create table Suppliers (
	SupplierID int primary key auto_increment,
	SupplierName varchar(100),
	SupplierContact int, 
	SupplierAddress varchar(100)
);


insert into  Person (FName, LName, DOB, Gender, Address, Contact, EmergencyContact, Email, PersonRole)
 values
('Tatenda', 'Kavu', '1980-01-01', 'Male', '11 Shiashe', '0555123456', '0559876543', 'tatenda.kavu@gmail.com', 'Faculty'),
('Kweku', 'Yamoah', '1994-03-22', 'Male', '12 Tesano', '0559876543', '0552345678', 'kweku.yamoah@gmail.com', 'Faculty'),
('Silas', 'Sangmin', '1996-08-30', 'Male', '22 Adabraka', '0555678901', '0558765432', 'silas.sangmin@gmail.com', 'Faculty'),
('Elijah', 'Boateng', '1974-02-10', 'Male', '23 Awoshie', '0552345678', '0551234567', 'elijah.boateng@gmail.com', 'Faculty'),
('Aba', 'Brown', '2002-11-05', 'Female', '104 Madina', '0558765432', '0555678901', 'aba.brown@gmail.com', 'Student'),
('James', 'Johnson', '2002-06-17', 'Female', '52 Aburi', '0551112222', '0552223333', 'james.johnson@yahoo.com', 'Guest'),
('Alice', 'Smith', '1995-01-12', 'Female', '102 Spintex', '0552223333', '0553334444', 'alice.smith@gmail.com', 'Staff'),
('Robert', 'Lee', '2004-09-25', 'Male', '56 Bone Rd, Orthoville', '0553334444', '0554445555', 'robert.lee@example.com', 'Student'),
('Nancy', 'Williams', '1990-12-14', 'Female', '78 Nerve Street, Aburi', '0554445555', '0555556666', 'nancy.williams@yahoo.com', 'Staff'),
('Henry', 'Brown', '1999-05-21', 'Male', '90 Marble Link, Legon', '0555556666', '0556667777', 'henry.brown@gmail.com', 'Student');


insert into NatembeaStaff
values
('1', 'Nurse', 'Ama', 'Doe', 0264567890, 'amadoe@yahoo.com', 345611, 'Mon-Fri 9AM-5PM'),
('2', 'General Practitioner', 'Jane', 'Smith', 0205678901, 'janesmith@yahoo.com', 234567, 'Tue-Sun 10AM-6PM'),
('3', 'Pharmacist', 'Alice', 'Johnson', 0546789012, 'alicejohnson@gmail.com', 345678, 'Mon, Wed, Fri 8AM-4PM'),
('4', 'Surgeon', 'Robert', 'Brown', 0567890123, 'robertbrown@gmail.com', 456789, 'Tue, Thu 9AM-5PM'),
('5', 'Physiotherapist', 'Mary', 'Davis', 0548901234, 'marydavis@yahoo.com', 567890, 'Mon-Fri 10AM-6PM'),
('6', 'Nurse', 'James', 'Miller', 0248901234, 'jamesmiller@gmail.com', 678901, 'Mon, Wed, Fri 8AM-3PM'),
('7', 'Nurse', 'Abena', 'Doe', 0264967890, 'abenadoe@yahoo.com', 148611, 'Mon,Fri 9AM-5PM'),
('8', 'Pharmacist', 'Gladys', 'Ayensu', 0205688901, 'gladys87@yahoo.com', 25567, 'Tue-Sun 10AM-6PM'),
('9', 'Pharmacist', 'Joel', 'Johnson', 0566789012, 'joeljohnson@gmail.com', 890678, 'Mon, Thu, Fri 8AM-4PM'),
('10', 'Doctor', 'Lian', 'Andrews', 0203890123, 'lianb@gmail.com', 302789, 'Tue 9AM-5PM'),
('11', 'Lab Physician', 'Clara', 'Obeng', 0569901234, 'clara223@yahoo.com', 115890, 'Mon, Fri 10AM-6PM'),
('12', 'Nurse', 'Joan', 'Miller', 0258901334, 'joanmiller@gmail.com', 675901, 'Mon, Tue, Fri 8AM-3PM');


insert into Emergency
values
(10000001, 1, '2024-06-01 10:30:00', 'Cardiac Arrest', 3),
(10000002, 2, '2024-07-03 14:45:00', 'Psychosocial disability', 4),
(10000003, 4, '2024-07-14 18:20:00', 'Fracture', 5),
(10000004, 7, '2024-07-22 22:10:00', 'Fracture', 6),
(10000005, 5, '2024-07-25 03:15:00', 'Pneumonia', 2),
(10000006, 6, '2024-07-26 08:50:00', 'Asthma Attack', 1),
(10000002, 3, '2024-07-27 14:45:00', 'Severe Allergic Reaction', 4),
(10000003, 8, '2024-07-29 18:20:00', 'Fracture', 5),
(10000004, 10, '2024-07-30 22:10:00', 'Fracture', 10),
(10000005, 9, '2024-08-01 03:20:00', 'Choking', 3);



insert into MedicalRecord 
values
(1, 1, '2024-07-01', 'Fever, Cough, Headache', '2024-07-15', 'Prescribed medication for fever and cough. Advised rest and hydration.'),
(2, 2, '2024-07-02', 'Lack of concentration, Social anxiety, paranoia', '2024-07-16', 'Referred to therapist for further evaluation.'),
(3, 3, '2024-07-03', 'Skin rash, Itching', '2024-07-17', 'Diagnosed with allergic reaction. Prescribed antihistamines.'),
(4, 4, '2024-07-04', 'Back pain, Limited mobility', '2024-07-18', 'Referred to orthopedist. Advised physical therapy.'),
(5, 5, '2024-07-05', 'Dizziness, Nausea', '2024-07-19', 'Ordered blood tests. Recommended dietary changes and hydration.'),
(6, 6, '2024-07-06', 'Migraine, Sensitivity to light', '2024-07-20', 'Prescribed migraine medication. Advised to avoid triggers.'),
(7, 7, '2024-07-03','Abdominal pain, Bloating', '2024-07-24', 'Suspected gastrointestinal issue. Ordered ultrasound and referred to gastroenterologist.' ),
(8, 8, '2024-07-04','Fatigue, Weight loss', '2024-07-25', 'Conducted comprehensive blood panel. Referred to endocrinologist.'),
(9, 9, '2024-07-05', 'Chest pain, Shortness of breath', '2024-07-23', 'Performed ECG. Referred to cardiologist for further evaluation.'),
(10, 10, '2024-07-06', 'Headache, Blurred vision', '2024-07-27', 'Ordered MRI. Referred to neurologist.');

insert into Diagnosis
 values
('1','Hypertension'),
('2', 'Diabetes Mellitus'),
('3', 'Asthma'),
('4', 'Migraine'),
('5', 'Hepatitis B'),
('6', 'Malaria'),
('7', 'Irritable Bowel Syndrome (IBS)'),
('8', 'Hyperthyroidism'),
('9', 'Angina Pectoris'),
('10', 'Migraine with Aura');

insert into Medication 
values
(1, 2, 'Lisinopril', 'ACE inhibitor used to treat high blood pressure', '10 mg once daily'),
(2,2, 'Metformin', 'Medication used to control blood sugar levels', '500 mg twice daily'),
(3, 3,'Albuterol', 'Bronchodilator used to treat asthma', '2 puffs every 4-6 hours as needed'),
(4,4, 'Sumatriptan', 'Medication used to treat migraine headaches', '50 mg as needed'),
(5,5, 'Cetirizine', 'Antihistamine used to relieve allergy symptoms', '10 mg once daily'),
(6, 6,'Paracetamol', 'For pain relief', '10 mg twice daily'),
(7, 7, 'Antispasmodic', 'For abdominal cramps', '20 mg three times daily'),
(8, 8, 'Levothyroxine', 'For thyroid hormone replacement', '50 mcg once daily'),
(9, 9, 'Nitroglycerin', 'For chest pain', '0.4 mg sublingually as needed'),
(10, 10, 'Sumatriptan', 'For migraine relief', '50 mg at onset of symptoms');


insert into MedicalMedications    
values
(1, 1, 1),
(2, 2, 2),
(3, 3, 3),
(4, 4, 4),
(5, 5, 5),
(6, 6, 6),
(7, 7, 7), 
(8, 8, 8), 
(9, 9, 9), 
(10, 10, 10);

insert into Specialists
values
(1, 'Cardiologist', 'Emma', 'Greene', 'emma.green@gmail.com', 101, 'General Hospital', 'Mon 9AM-5PM'),
(2, 'Dermatologist', 'Liam', 'Brown', 'liam.brown@gmail.com', 102, 'Aneeja Clinic', 'Tue 10AM-4PM'),
(3, 'Neurologist', 'Olivia', 'Koomson', 'olivia.white@yahoo.com', 103, 'Sibakon Clinic', 'Wed 8AM-2PM'),
(4, 'Optometrist', 'Noah', 'Owusu', 'noah.black@yahoo.com', 104, 'Physiotherapy Institute', 'Thu 11AM-6PM'),
(5, 'Physician', 'Ava', 'Davidson', 'ava.blue@gmail.com', 105, 'Korle Bu', 'Fri 9AM-3PM');

insert into Appointment
values
(1, 1,1, '2024-08-01 10:00:00', 'Routine Check-up', 'Specialist'),
(2, 2,2, '2024-08-02 11:00:00', 'Skin rash', 'General'),
(3, 3, 3,'2024-08-03 09:30:00', 'Headache', 'General'),
(4, 4, 4,'2024-08-04 14:00:00', 'Knee pain', 'General'),
(5, 5, 5,'2024-08-05 13:00:00', 'Annual physical', 'Specialist');

insert into AppointmentIDs 
values
(1, 1,1),
(2, 2,2),
(3, 3,3),
(4, 4,4),
(5, 5,5);

insert into Admission (PersonID, AdmissionDate, DischargeDate, Ward, BedNumber) 
values
(1, '2024-08-01 12:00:00', '2024-08-05 10:00:00', 'Cardiology', 101),
(2, '2024-08-02 13:00:00', '2024-08-06 11:00:00', 'Dermatology', 202),
(3, '2024-08-03 15:00:00', '2024-08-07 09:00:00', 'Neurology', 303),
(4, '2024-08-04 17:00:00', '2024-08-08 08:00:00', 'Orthopedics', 404),
(5, '2024-08-05 19:00:00', '2024-08-09 07:00:00', 'Dermatology', 505);

insert into InPatient (AppointmentID, AdmissionDate, Ward) 
values
(1, '2024-08-01 12:00:00', 'Cardiology'),
(2, '2024-08-02 13:00:00', 'Dermatology'),
(3, '2024-08-03 15:00:00', 'Neurology'),
(4, '2024-08-04 17:00:00', 'Orthopedics'),
(5, '2024-08-04 17:25:00', 'Orthopedics');


insert into OutPatient (AppointmentID, VisitDate) 
values
(1, '2024-08-01 10:00:00'),
(2, '2024-08-02 11:00:00'),
(3, '2024-08-03 09:30:00'),
(4, '2024-08-04 14:00:00'),
(5, '2024-08-05 13:00:00');

INSERT INTO Referral (AppointmentID, VisitDate, ReferredHospital, HospitalLocation, AdditionalRequirements)
 VALUES
(1, '2024-08-01 10:00:00', 'Heart Center', 'Downtown', 'Follow-up with cardiologist. Bring all previous medical records'),
(2, '2024-08-02 11:00:00', 'Therapeutic Center', 'Uptown', 'Fast for 12 hours before visit'),
(3, '2024-08-03 09:30:00', 'Brain Institute', 'Midtown', 'Arrange for a caregiver'),
(4, '2024-08-04 14:00:00', 'Joint Center', 'West End', 'Avoid food and drink for 6 hours'),
(5, '2024-08-05 13:00:00', 'Children\'s Clinic', 'East Side', 'Bring immunization records');

INSERT INTO SpecializedTreatment (AppointmentID, TreatmentDescription, TreatmentDate) 
VALUES
(1, 'Cardiac catheterization', '2024-08-01 14:00:00'),
(2, 'Biopsy', '2024-08-02 15:00:00'),
(3, 'MRI scan', '2024-08-03 11:00:00'),
(4, 'Arthroscopy', '2024-08-04 16:00:00'),
(5, 'Vaccination', '2024-08-05 12:00:00');


INSERT INTO Inventory (MedicationID, QtyAvailable, StockDate, Expiry, Manufacturing, Supplier)
 VALUES
(1, 50, '2024-07-01', '2025-07-01', '2024-01-01', 'Pharma Inc.'),
(2, 100, '2024-07-02', '2025-07-02', '2024-02-01', 'HealthCorp'),
(3, 200, '2024-07-03', '2025-07-03', '2024-03-01', 'MedSupply Co.'),
(4, 150, '2024-07-04', '2025-07-04', '2024-04-01', 'Wellness Ltd.'),
(5, 75, '2024-07-05', '2025-07-05', '2024-05-01', 'BioMed Group');

INSERT INTO Suppliers  
VALUES
(1,'Pharma Inc.', 0234567890, '123 Pharma St.'),
(2,'HealthCorp', 0245678901, '456 Health Ave.'),
(3,'MedSupply Co.', 0556789012, '789 Med Blvd.'),
(4,'Wellness Ltd.', 0567890123, '101 Wellness Rd.'),
(5,'BioMed Group', 0568901234, '202 BioMed Dr.');



select * from Person;
select * from NatembeaStaff;
select * from MedicalRecord;
select * from Diagnosis;
select * from Medication;
select * from MedicalMedications;
select * from Specialists;
select * from Appointment;
select * from Admission;
select * from InPatient;
select * from OutPatient;
select * from SpecializedTreatment;
select * from Inventory;
select * from Suppliers;
select * from Emergency;
select * from Referral;

-- Functionality 1: Track Patient Appointments
SELECT 
    a.AppointmentID, 
    p.FName AS PatientFirstName, 
    p.LName AS PatientLastName, 
    s.FName AS SpecialistFirstName, 
    s.LName AS SpecialistLastName, 
    a.AppointmentDate, 
    a.Reason
FROM 
    Appointment a
INNER JOIN 
    Person p ON a.PersonID = p.PersonID
INNER JOIN 
    Specialists s ON a.SpecialistID = s.SpecialistID
ORDER BY 
    a.AppointmentDate DESC;
    
    -- Functionality 2: Monitor Medication Inventory
SELECT 
    m.MedName, 
    m.Dosage, 
    i.QtyAvailable
FROM 
    Medication m
INNER JOIN 
    Inventory i ON m.MedicationID = i.MedicationID
ORDER BY 
    m.MedName;
    
-- 3. Find the total number of medications in the inventory, grouped by the supplier, and sorted by the total quantity available in descending order.
SELECT 
    Inventory.supplier,
    SUM(Inventory.QtyAvailable) AS TotalQuantity
FROM
    Inventory
GROUP BY
    Inventory.supplier
ORDER BY
    TotalQuantity DESC;


-- Functionality 4: Record Emergency Visits
-- Using CTE to record emergency visits
WITH EmergencyVisitsCTE AS (
    SELECT 
        e.EmergencyID, 
        p.FName, 
        p.LName, 
        e.EmergencyDate, 
        e.EmergencyType
    FROM 
        Emergency e
    INNER JOIN 
        Person p ON e.PersonID = p.PersonID
    WHERE 
        e.EmergencyDate is not null
        AND e.EmergencyType is not null
)
SELECT 
    EmergencyID, 
    FName, 
    LName, 
    EmergencyDate, 
    EmergencyType
FROM 
    EmergencyVisitsCTE
ORDER BY 
    EmergencyDate DESC;



    -- Functionality 5: Medication Usage in Medical Records
SELECT 
    p.FName, 
    p.LName, 
    m.MedName, 
    r.VisitDate
FROM 
    MedicalMedications mm
INNER JOIN 
    Medication m ON mm.MedicationID = m.MedicationID
INNER JOIN 
    MedicalRecord r ON mm.MedicalRecordID = r.RecordID
INNER JOIN 
    Person p ON r.RecordPatientID = p.PersonID
WHERE 
    m.MedName LIKE '%Paracetamol%'
ORDER BY 
    r.VisitDate;
    
-- Functionality 6: Specialist Appointment Schedules
SELECT 
    s.FName, 
    s.LName, 
    COUNT(a.AppointmentID) AS NumberOfAppointments
FROM 
    Specialists s
LEFT JOIN 
    Appointment a ON s.SpecialistID = a.SpecialistID
GROUP BY 
    s.SpecialistID
ORDER BY 
    NumberOfAppointments DESC;
    
    -- Functionality 7: Patient Admission Records
SELECT 
    p.FName, 
    p.LName, 
    a.AdmissionDate, 
    a.DischargeDate
FROM 
    Admission a
INNER JOIN 
    Person ap ON a.PersonID = ap.PersonID
INNER JOIN 
    Person p ON ap.PersonID = p.PersonID
WHERE 
    a.DischargeDate IS NOT NULL
ORDER BY 
    a.AdmissionDate;
    
    -- 8. Find the names of all Natembea staff members who have handled emergencies, excluding those who have not handled any emergencies, sorted alphabetically by last name.
SELECT DISTINCT
    NatembeaStaff.Fname,
    NatembeaStaff.Lname
FROM
    NatembeaStaff
JOIN
    Emergency ON NatembeaStaff.NatembeaStaffID = Emergency.NatembeaStaffID
ORDER BY
    Lname;
    
    


















