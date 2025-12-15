# Info21 v1.0 — Data Analysis and Statistics for School 21

## Overview

The **Info21 v1.0** project involves creating a database with data about School 21 and writing procedures and functions to retrieve information, as well as procedures and triggers to change it.

---

## Logical View of the Database

The logical view of the database for the Info21 v1.0 project represents the organization and relationship of the data within the database. Here's a brief overview:

- **Peers table**: Stores information about the peers.  
- **Tasks table**: Stores information about the tasks.  
- **Check status**: Enumeration type that defines the possible states of a check (`Start`, `Success`, `Failure`).  
- **P2P Table**: Records the details of the peer-to-peer (P2P) checks.  
- **Verter Table**: Records the details of the checks conducted by Verter.  
- **Checks table**: Records the details of the checks conducted on the tasks.  
- **TransferredPoints table**: Records the details of the peer points transferred during P2P checks.  
- **Friends table**: Records the details of the friendships among the peers.  
- **Recommendations table**: Records the details of the recommendations made by the peers.  
- **XP Table**: Records the details of the XP earned by the peers.  
- **TimeTracking table**: Records the details of the peers' visits to campus.

---

## Tasks

### Task 1: Database Creation  
**File**: `part1.sql`  
A script that creates the database and all the tables described in the logical view of the database.

### Task 2: Changing Data  
**File**: `part2.sql`  
A script that includes:
- Procedures for adding a P2P check  
- Procedures for adding a check by Verter  
- Triggers for changing records in the `P2P` and `XP` tables  

### Task 3: Getting Data  
**File**: `part3.sql`  
A script that includes functions to:
- Return the `TransferredPoints` table in a more human-readable form  
- Return a table in the format: `username`, `name of the checked task`, `number of XP received`  
- Find the peers who have not left campus for the whole day  
- Calculate the change in the number of peer points of each peer using the `TransferredPoints` table  
- Additional analytical and reporting functions  

### Task 4: Metadata  
**File**: `part4.sql`  
Creates a separate database for testing the procedures and implements the following utility stored procedures:
- Destroy all tables in the current database  
- Output a list of names and parameters of all scalar user-defined SQL functions in the current database  
- Destroy all SQL DML triggers in the current database  
- Output names and descriptions of object types that contain a string specified by a procedure parameter  

---

> This project is developed as part of the curriculum at **School 21** and serves as a practical exercise in relational database design, SQL programming, and data analysis.