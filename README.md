# README

## SCOUT ASSESSMENT SCHEDULER

The Scout Assessment Scheduler is a command-line application backed by a MySQL database. Scouting America administrative volunteers use it to plan camp program assessments and staff them with volunteer assessors. It manages volunteers, camps, programs, assessments, and assignments, and it enforces the scheduling and staffing rules such as lead experience, team size, and date conflicts.

---

### Project Structure

```text
scouting_america_assessments/
├── db/
│   ├── SCOUT_ASSESSMENT_DDL.sql        # Creates the scout_assessment schema, views, triggers, procedures
│   └── SCOUT_ASSESSMENT_SEED_UAT.sql   # Optional fictional test data (never run against production)
├── user-interface/
│   ├── main.py                         # Entry point: starts the CLI
│   ├── config.py                       # Your local DB credentials (you create this; git-ignored)
│   ├── db_connection.py                # Opens the MySQL connection using config.py
│   ├── actions.py                      # Menu actions (add, update, delete, assign, etc.)
│   ├── pages.py                        # Menu/page hierarchy
│   ├── window.py                       # Window class for rendering menus and pagination
│   ├── prompts.py                      # User input prompts and validation
│   └── display_support.py              # Screen and output helpers
├── relational_model.png
├── requirements.txt
└── README.md
```

---

### Configuration

> [!IMPORTANT]
> Before running the application, **create a `config.py`** file inside the `user-interface` sub-directory. The application imports `DATABASE` from this file to connect to MySQL.

Populate it with your database connection details. Replace each value with your own; `port` must be an integer (MySQL's default is `3306`), and `database` should be `scout_assessment` unless you renamed the schema in the DDL script:

```python
# user-interface/config.py
DATABASE = {
    'user': 'your_mysql_user',
    'password': 'your_mysql_password',
    'host': 'localhost',
    'port': 3306,
    'database': 'scout_assessment',
}
```

> [!WARNING]
> `config.py` holds credentials in plain text. It is listed in `.gitignore`, so **never commit it or rename it** to something that isn't ignored. Use a dedicated MySQL account with only the privileges the application needs rather than `root`.

**Database setup:** run `db/SCOUT_ASSESSMENT_DDL.sql` to create the schema. If you want test data, run `db/SCOUT_ASSESSMENT_SEED_UAT.sql` afterward. For example:

```bash
mysql -u your_mysql_user -p < db/SCOUT_ASSESSMENT_DDL.sql
mysql -u your_mysql_user -p < db/SCOUT_ASSESSMENT_SEED_UAT.sql   # optional
```

| Requirement | Details |
|---|---|
| **Database scripts** | Compatible with MySQL 8.0.16+. |
| **Python** | The program was developed using **Python 3.12.2**, but will run on Python versions >= 3.10. |
| **Libraries** | All additional Python library requirements can be found in a **`requirements.txt`** file. |

To **run** the CLI program, install the dependencies from the project root, navigate to the `user-interface` sub-directory, then execute `main.py`:

```bash
pip install -r requirements.txt
cd user-interface
python main.py
```

---

### Relational Model

![alt text](relational_model.png)

#### Note on Constraints, Business Logic, and Implementation

<details open>
<summary><b>Volunteer Entity</b></summary>

| # | Constraint / Business Logic | Implementation |
|:-:|---|---|
| 1 | experience_baseline field values (`'EXPERIENCED'`, `'NEW'`); allow volunteers to be added under assumption of having experience | DDL |
| 2 | Prevent deactivation if assigned to pending assessment(s) | Python |
| 3 | Volunteers should not be deleted once inserted, only marked as active_ind = 'False' | Python |


</details>

<details open>
<summary><b>Camp Entity</b></summary>

| # | Constraint / Business Logic | Implementation |
|:-:|---|---|
| 1 | country field defaults to `'United States'` | DDL |
| 2 | state field must be populated if country is `'United States'`; null otherwise | DDL / Python |

</details>

<details open>
<summary><b>Program Entity</b></summary>

| # | Constraint / Business Logic | Implementation |
|:-:|---|---|
| 1 | target_score value must be greater than 0 | DDL |

</details>

<details open>
<summary><b>Assessment Entity</b></summary>

| # | Constraint / Business Logic | Implementation |
|:-:|---|---|
| 1 | Unique on (camp_id, program_id, assessment_year); assessment_year is a stored field derived from assessment_dt | DDL |
| 2 | status field values (`'PLANNED'`, `'FILLED'`, `'COMPLETED'`) | DDL |
| 3 | score cannot be populated until assessment status is `'COMPLETED'` | DDL / Python |
| 4 | assessment_dt must be in the future; updating the date has the same constraint | DDL / Python |
| 5 | required_assessors value must be greater than 0 | DDL |
| 6 | Completed assessments cannot be updated | Python |
| 7 | Set status field to `'FILLED'` whenever the number of assignments matches required_assessors; status reverts when assignments are reduced | DDL - Procedure/Trigger |
| 8 | score value must be greater than or equal to 0 and cannot exceed program's target_score value | DDL - Trigger |
| 9 | assessment_dt cannot be updated to a date that causes a volunteer scheduling conflict | DDL - Trigger |
| 10 | Assessments in `'COMPLETED'` status cannot be deleted | Python |
| 11 | Prohibit required_assessors from being updated to a value smaller than the existing number of assignments | DDL - Trigger |
| 12 | Prohibit update to `'COMPLETED'` status when no lead is assigned | DDL - Trigger |

</details>

<details open>
<summary><b>Assessment Assignment Entity</b></summary>

| # | Constraint / Business Logic | Implementation |
|:-:|---|---|
| 1 | role_code field values (`'LEAD'`, `'ASSESSOR'`, `'ALTERNATE'`) | DDL |
| 2 | role_code cannot be `'LEAD'` unless the volunteer is experienced; experienced is defined as a volunteer having `'EXPERIENCED'` as experience_baseline or having been assigned to an assessment with `'COMPLETED'` status | DDL - Views, Trigger / Python |
| 3 | Number of assigned volunteers cannot exceed required_assessors for an assessment | DDL - Trigger |
| 4 | Only one role_code can be assigned as `'LEAD'` per assessment | DDL |
| 5 | A volunteer can only be assigned once to a single assessment | DDL |
| 6 | Volunteer must be active to be assigned | DDL - Trigger / Python |
| 7 | Not more than half of the required_assessors value can be inexperienced (complement of experienced definition above) | DDL - Views, Python |
| 8 | A volunteer cannot be assigned as role_code `'LEAD'` if they led the last three consecutive assessments for a unique (camp, program) combination | DDL - Trigger |
| 9 | No additional volunteers can be assigned once the number of required assessors is reached; any assignment beyond the required_assessors value must have role_code `'ALTERNATE'`; volunteers with role_code `'ALTERNATE'` cannot be assigned until required_assessors is met | DDL - Trigger / Python |
| 10 | When an assessor is dropped from a pending assessment, if alternates have been assigned, one is automatically promoted to role_code = `'ASSESSOR'` (note: experience, scheduling, etc. constraints still apply) | Python |

</details>

---

### User Flow Chart

![alt text](app_workflow_diagram.png)

---

## Lessons Learned

### Technical Expertise Gained

Completing this project required us to apply the core concepts covered throughout the Database Management Systems course, including entity-relationship (E-R) modeling, relational schema mapping, database normalization, SQL (DDL, DML, and TCL), view creation, user-facing application development with Python, and database administration.

In several instances, satisfying user requirements challenged us to expand our understanding of these topics beyond the material presented in lectures and assigned readings. We gained substantial experience implementing complex inter-table dependencies and logical constraints, including the use of database triggers and stored procedures. Additionally, we independently learned to use `mysql.connector`, the Python module provided by the `mysql-connector-python` package, to develop our command-line interface (CLI) and implement additional application-level validation.

The technical expertise gained throughout this project also extended beyond the core concepts of database management. Developing the CLI required us to apply object-oriented programming (OOP) principles and foundational programming concepts, including loops, conditionals, and function design. We implemented a stack data structure to manage navigation between application menus and incorporated defensive programming techniques and layered error handling to improve application reliability.

Technical learning occurred at nearly every stage of development. Even seemingly straightforward requirements, such as implementing our database using the MySQL relational database management system (RDBMS), challenged us to adapt our existing knowledge and become proficient with unfamiliar tools and environments. As a result, we developed greater technical versatility, adaptability, and confidence in addressing the challenges commonly encountered in real-world software development.

### Insights

Our growth throughout this project was not limited to technical proficiency. The development process also provided valuable insights into stakeholder communication, requirements management, collaborative decision-making, and the iterative nature of database and application development.

Gathering and refining user requirements proved particularly instructive. We practiced formulating questions to identify stakeholder needs, clarify ambiguous expectations, and translate operational requirements into database structures and application functionality. We also observed firsthand how initial specifications evolve through stakeholder review and feedback. Some requirements introduced later in development, such as limiting the number of consecutive years a volunteer could serve as lead assessor for a particular camp-program assessment, were challenging to implement within our existing design. However, these experiences reflected a common reality of software development: requirements often change as stakeholders review documentation, evaluate prototypes, and develop a clearer understanding of the system's capabilities.

This experience reinforced the importance of iterative development and proactive planning. Recognizing that changes are likely to occur, we found it beneficial to establish intermediate milestones and prioritize incremental delivery and team review rather than relying on a single, comprehensive release near the project deadline. This approach provided opportunities to identify problems earlier and incorporate feedback before those problems became more difficult to address.

Determining where to implement user-defined constraints and application logic presented another significant challenge. We discovered that database design often requires balancing technical considerations with practical trade-offs. Many advanced requirements could be implemented through multiple approaches, each with different implications for complexity, maintainability, and data integrity. For example, we frequently had to evaluate whether specific business rules should be enforced through database constraints, triggers, or stored procedures, or handled within the Python application. These decisions demonstrated that effective database development requires not only technical knowledge but also sound judgment in selecting appropriate implementation strategies.

Perhaps our most significant realization was that a seemingly straightforward application can quickly become complex. As requirements gathering progressed, individual specifications became increasingly nuanced, and each clarification introduced additional design considerations. Although iterative development helped us manage this complexity, we also came to appreciate the importance of thorough preliminary modeling and consistent, organized documentation.

Initially, our approach to documenting user requirements was relatively informal, particularly when new requirements emerged after our initial stakeholder discussions. We relied heavily on the E-R diagram as a central reference for the system's design, without maintaining a sufficiently detailed record of individual requirements and their intended implementation. As development progressed, it became apparent that this level of organization was inadequate. Only after adopting a more systematic approach to documenting requirements, defining test cases, and identifying the mechanisms responsible for enforcing specific constraints were we able to make more consistent progress.

Ultimately, this experience demonstrated that effective database development depends as much on communication, planning, and documentation as it does on technical implementation. These lessons will inform how we approach future collaborative software development projects.

### Future Work

Looking ahead, we envision the database and its accompanying CLI application being used annually by Scouting America volunteers responsible for coordinating camp assessments.

As users gain experience with the application, feedback regarding usability, operational challenges, and desired functionality will help identify opportunities for improvement. This feedback should be systematically documented to guide incremental updates and inform the potential transition to a more sustainable web-based application.

In anticipation of these developments, we have identified several opportunities for future enhancement:

1. **Security and Access Management:** Develop a comprehensive approach to database security, user authentication, and access control. The current application does not implement a dedicated login or authorization system, nor have we established a formal authorization matrix defining user roles and permissions through Data Control Language (DCL). Future development should address these limitations and incorporate appropriate encryption and data protection measures, particularly given the volunteer contact information already maintained in the database.

2. **Expanded Data Collection:** Introduce additional attributes to capture more detailed information about assessments, camps, and volunteers. Examples include time spent on-site, camp capacity, additional administrative contacts, and volunteer scheduling preferences.

3. **Automated Notifications:** Implement automated messages and alerts to inform volunteers of assessment schedule changes, upcoming assignments, cancellations, and unmet staffing requirements. This functionality could reduce administrative coordination and improve communication among assessment teams.

4. **Volunteer Engagement and Recognition:** Expand the tracking and reporting of volunteer activity to support recognition programs and encourage continued participation. Features could include summaries of completed assignments, service milestones, and recognition of sustained volunteer contributions.

5. **Web-Based Application and Self-Scheduling:** Transition the CLI into a web-based application that supports multiple users and allows eligible volunteers to express availability, request assessment assignments, or manage their participation. This expansion would require additional consideration of authentication, authorization, and concurrent database access.

6. **Concurrency and Transaction Management:** Improve concurrency handling through deliberate transaction management, appropriate locking strategies, and optimized application workflows. The current implementation relies primarily on InnoDB's default transactional behavior and locking mechanisms. Although InnoDB provides support for ACID-compliant transactions, a production system with multiple concurrent users would benefit from further evaluation of transaction isolation, lock duration, contention, and performance.

7. **Database Performance Optimization:** Introduce additional indexes and refine query execution strategies as application usage patterns become established. Performance monitoring could help identify frequently accessed records, computationally expensive queries, and opportunities for optimization.

8. **Expanded Reporting and Quick Views:** Develop additional predefined queries, reports, and Quick Views based on common user requests. These features could provide assessment coordinators with more comprehensive insights into volunteer availability, assignment history, camp assessment schedules, and program activity.

Together, these enhancements would provide a pathway for transforming the current academic implementation into a more comprehensive and sustainable assessment management system. Future development should prioritize features based on stakeholder feedback, operational value, and the resources available for long-term maintenance.
