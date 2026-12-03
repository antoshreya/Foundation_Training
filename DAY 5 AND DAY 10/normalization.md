# Hospital Patient Records – Normalisation up to 3NF

## 1. Business Scenario

A hospital maintains patient records in a single wide table containing patient details, doctor details, department details, visit information and billing information.

The table stores the following information:

- Patient ID
- Patient Name
- Address
- Doctor Name
- Department
- Visit Date
- Diagnosis
- Prescription
- Bill Amount

The hospital wants to normalise this table up to Third Normal Form (3NF) by separating Patient, Doctor, Department, Visit and Billing into individual tables.


### Initial Table

| PatientID | PatientName | Address | DoctorName | Department | VisitDate | Diagnosis | Prescription | BillAmount |
|---|---|---|---|---|---|---|---|---|
| P01 | Nila | Peelamedu | Ishan, Ishan | Cardiology, Cardiology | 10-Nov, 15-Nov | Heart problem, Chest pain | Tablets, Medicine | 1200, 500 |
| P02 | Kavin | Dharapuram | Tara | Neurology | 16-Nov | Migraine | Tablets | 800 |


## 3. First Normal Form (1NF)

### Rule

A table is in First Normal Form when:

1. Every column contains only atomic (single) values.
2. Each row should be unique.


### Decomposition

We separate the multiple visit details into individual rows.

### Patient Visit Table – 1NF

| PatientID | PatientName | Address | DoctorName | Department | VisitDate | Diagnosis | Prescription | BillAmount |
|---|---|---|---|---|---|---|---|---:|
| P01 | Nila | Peelamedu | Ishan | Cardiology | 10-Nov | Heart problem | Tablets | 1200 |
| P01 | Nila | Peelamedu | Ishan | Cardiology | 15-Nov | Chest pain | Medicine | 500 |
| P02 | Kavin | Dharapuram | Tara | Neurology | 16-Nov | Migraine | Tablets | 800 |

### Candidate Key

For this example, assume that a patient can have only one visit on a particular date.

The combination of PatientID and VisitDate uniquely identifies each visit.

**Composite Candidate Key:**

`(PatientID, VisitDate)`

A composite key is a key formed using two or more attributes.

### Prime and Non-Prime Attributes

**Prime attributes:**
- PatientID
- VisitDate

These attributes are part of the candidate key.

**Non-prime attributes:**
- PatientName
- Address
- DoctorName
- Department
- Diagnosis
- Prescription
- BillAmount

These attributes are not part of the candidate key.



## 4. Second Normal Form (2NF)

### Rule

A table is in Second Normal Form when:

1. It must satisfy 1NF.
2. Every non-prime attribute must depend on the entire candidate key.
3. There must be no partial dependency.

### Identify the Partial Dependency

Our composite candidate key is:

`(PatientID, VisitDate)`

Now examine the functional dependencies:

| Functional Dependency | Explanation |
|---|---|
| PatientID → PatientName | PatientID determines the patient's name. |
| PatientID → Address | PatientID determines the patient's address. |
| (PatientID, VisitDate) → DoctorName | The visit identifies the doctor for that visit. |
| (PatientID, VisitDate) → Department | The visit identifies the department for that visit. |
| (PatientID, VisitDate) → Diagnosis | Diagnosis belongs to a particular visit. |
| (PatientID, VisitDate) → Prescription | Prescription belongs to a particular visit. |
| (PatientID, VisitDate) → BillAmount | Bill amount belongs to a particular visit. |

We can identify the following dependencies:

`PatientID → PatientName`

`PatientID → Address`

PatientName and Address depend only on PatientID, which is a part of the composite key.

They do not depend on the complete composite key `(PatientID, VisitDate)`.

This is called **Partial Dependency**.

### Decomposition to Remove Partial Dependency

We move patient information into a separate Patient table.

#### Table 1: Patient

| PatientID (PK) | PatientName | Address |
|---|---|---|
| P01 | Nila | Peelamedu |
| P02 | Kavin | Dharapuram |

#### Table 2: Visit (After 2NF)

| PatientID (FK) | VisitDate | DoctorName | Department | Diagnosis | Prescription | BillAmount |
|---|---|---|---|---|---|---:|
| P01 | 10-Nov | Ishan | Cardiology | Heart problem | Tablets | 1200 |
| P01 | 15-Nov | Ishan | Cardiology | Chest pain | Medicine | 500 |
| P02 | 16-Nov | Tara | Neurology | Migraine | Tablets | 800 |

**Candidate Key of Visit:**

`(PatientID, VisitDate)`

PatientID is also a foreign key referencing the Patient table.



---

## 5. Third Normal Form (3NF)

### Rule

A table is in Third Normal Form when:

1. It must satisfy 2NF.
2. It must not contain transitive dependencies.
3. Non-prime attributes must depend directly on a candidate key, not on another non-prime attribute.

### Identify the Transitive Dependency

Consider the Visit table after 2NF:

| PatientID | VisitDate | DoctorName | Department | Diagnosis | Prescription | BillAmount |
|---|---|---|---|---|---|---:|
| P01 | 10-Nov | Ishan | Cardiology | Heart problem | Tablets | 1200 |
| P01 | 15-Nov | Ishan | Cardiology | Chest pain | Medicine | 500 |
| P02 | 16-Nov | Tara | Neurology | Migraine | Tablets | 800 |

For this example, assume each doctor belongs to one department.

The functional dependency is:

`DoctorName → Department`

The composite key determines DoctorName, and DoctorName determines Department.

Therefore:

`(PatientID, VisitDate) → DoctorName → Department`

Department is a non-prime attribute that depends on the candidate key through another non-prime attribute, DoctorName.



### Decomposition to Remove Transitive Dependency


### Table 3: Department

| DepartmentID (PK) | DepartmentName |
|---|---|
| DEP01 | Cardiology |
| DEP02 | Neurology |

### Table 4: Doctor

| DoctorID (PK) | DoctorName | DepartmentID (FK) |
|---|---|---|
| D01 | Ishan | DEP01 |
| D02 | Tara | DEP02 |

Here:

- DoctorID uniquely identifies a doctor.
- DepartmentID connects the doctor to the Department table.
- DepartmentID is a foreign key in Doctor.


### Table 5: Visit 

| VisitID (PK) | PatientID (FK) | DoctorID (FK) | VisitDate | Diagnosis | Prescription |
|---|---|---|---|---|---|
| V01 | P01 | D01 | 10-Nov | Heart problem | Tablets |
| V02 | P01 | D01 | 15-Nov | Chest pain | Medicine |
| V03 | P02 | D02 | 16-Nov | Migraine | Tablets |




### Table 6: Billing

| BillID (PK) | VisitID (FK) | BillAmount |
|---|---|---:|
| B01 | V01 | 1200 |
| B02 | V02 | 500 |
| B03 | V03 | 800 |

### Explanation

- BillID uniquely identifies a bill.
- VisitID references the corresponding visit.
- BillAmount stores the amount charged for that visit.



### Relationships

1. One patient can have multiple visits.
2. One doctor can attend multiple visits.
3. One department can have multiple doctors.
4. Each visit is associated with one patient and one doctor.
5. Each visit has one bill in this example.

---


## 9. Important Technical Concepts

| Concept | Meaning | Hospital Example |
|---|---|---|
| Functional Dependency | One attribute determines another attribute | PatientID → PatientName |
| Candidate Key | Minimal attribute or combination that uniquely identifies a row | (PatientID, VisitDate), under our assumption |
| Composite Key | Key consisting of multiple attributes | (PatientID, VisitDate) |
| Prime Attribute | Attribute that belongs to a candidate key | PatientID, VisitDate |
| Non-Prime Attribute | Attribute that does not belong to any candidate key | PatientName, Address |
| Partial Dependency | A non-prime attribute depends on only part of a composite candidate key | PatientID → PatientName |
| Transitive Dependency | A non-prime attribute depends on the key through another non-prime attribute | DoctorName → Department |


# Hospital Patient Records – Denormalization

## 1. What is Denormalization?

Denormalization is the process of combining data from different tables or storing duplicate data to make data retrieval faster.

In our HospitalDB, patient, doctor, department, visit and billing details are stored in separate tables to avoid data duplication.However, when the hospital frequently generates reports, joining multiple tables can take more time. In this situation, denormalization can help improve read performance.



Suppose the hospital manager wants to view patient name, doctor name, department and bill amount.

In the normalized database, these details are stored in different tables. We need to join multiple tables to retrieve them.

Instead, we can create a separate reporting table called `HospitalReport`.

| VisitID | PatientName | DoctorName | DepartmentName | BillAmount |
|---|---|---|---|---|
| V01 | Nila | Ishan | Cardiology | 1200 |
| V02 | Nila | Ishan | Cardiology | 500 |
| V03 | Kavin | Tara | Neurology | 800 |

Now, the hospital can retrieve report details from one table without repeatedly joining all the original tables.



