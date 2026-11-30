# README

## SCOUT ASSESSMENT SCHEDULER

The Scout Assessment Scheduler is a command-line application backed by a MySQL database. Scouting America administrative volunteers use it to plan camp program assessments and staff them with volunteer assessors. It manages volunteers, camps, programs, assessments, and assignments, and it enforces the scheduling and staffing rules listed under [Note on Constraints, Business Logic, and Implementation](#note-on-constraints-business-logic-and-implementation), such as lead experience, team size, and date conflicts.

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

> [!NOTE]
> TODO

---

### Lessons Learned

#### Technical Expertise Gained

Completing this project required practice with all core topics covered in this Database Management Systems course, including ER diagramming, Relational Model mapping, DB normalization, SQL (DDL, DML, and TCL), view creation, user-facing application development (with Python), and DB administration. In several instances, satisfying user requirements pushed us to expand our understanding of these topics beyond the material presented in lectures or the assigned texts. A substantial amount was learned about various methods for achieving nuanced inter-table dependencies or logical constraints. For example, we learned when and how to write triggers and procedures. Additionally, we self-instructed on the use of mysql.connector, the Python package we relied upon to develop the CLI application and to supplement some of the more sophisticated rules. 

Technical expertise gained throughout the completion of this project also extended beyond the core themes of Database Management Systems. The CLI component required us to practice OOP constructs and other foundational programming concepts such as loops, conditionals, and function design. We implemented a stack data structure to control pagination. Also, we practiced defensive, layered error handling throughout. 

In summary, technical learning occurred at every step in the process. Even obstacles as unassuming as the requirement that we develop using the MySQL RDBMS pushed us to diversify our skillset beyond the scope of the classroom. As a result, we have each become more nimble and resilient in the technical adaptation required by most real-world scenarios. 

#### Insights

Our growth in working on this project was not limited to technical practice.

The process of obtaining "business" or user-requirements taught us valuable lessons about coordination and the iterative nature of designing and implementing databases or connected applications. We practiced developing questions to elicit and refine requirements. Similarly, we observed first-hand how initial specs and development evolve follwing review and feedback. Some later-stage requirements, such as limiting the number of times a lead could consecutively serve for a particular camp-program, were challenging to implement and forced us to think within the constraints of what we had already developed. This was good real-world experience, as often specs are revised after users have tangible documentation or begin interacting with early releases. In this instance, it also taught us a valuable lesson about planning. Given the expectation that *something* will change, we found it prudent to expedite timelines, prioritizing incremental delivery and team review over a single big-bang release near the project's due date.

Strategizing optimal placements for user-defined constraints and logic was also not an easy task. Perhaps it belongs in the "Technical Expertise Gained" section, but we found decision-making around this theme to be equally art and science. In most cases, there were many possible implementation approachs for advanced logic or workflows. As a result, we learned important realities about making trade-offs with respect to relaxing logical constraints in the database and enforcing them through the user-application, or vice versa.

Ultimately, the greatest lesson learned was that something seemingly simple can quickly become complex. As requirement gathering progressed, requirements became more nuanced and demanding to implement. Also, the act of requirement gathering evoked many questions that progressively introduced an increasing number of considerations. Again, we found that approaching the process iteratively was one of the most effective remedies; however, we have also come to realize the massive, indispensable benefit of upfront diagramming and continuous, consistent, and organized documentation of requirements. At first, we did an informal job of documenting specific user requirements, particularly when they were not included in the first dialogue with our user. We settled for the ERD as a catch-all document. It was only as we began developing that it became clear that the level of organization was inadequate. Only once we devised a more exact approach to listing testing requirements and designating the specific mechanisms of implementation were we able to make meaningful progress with delivery.

#### Future Work

Moving forward, we envision this CLI application and database being leveraged annually by Scouting America administrative volunteers.

After these users have spent some time interacting with the CLI tool, patterns in feedback regarding experience and desired features should begin to emerge. This feedback should be documented for interim updates and ultimately to inform conversion to a sustainable web-based application. 

In anticipation of user feedback, we have identified some possible areas for enhanced functionality. These include the following:

1. Develop a robust solution around DB security and access provisioning. We have not implemented a login authorization feature, nor have we established clear permissions using DCL and an "authorization matrix". If sensitive information were to be added, encryption should also be added.
2. Track more granular information about assessments or other entities (e.g., time on-site, camp size, additional contact information or preferences)
3. Generate automated messages/alerts to volunteers regarding schedule updates or unmet staffing needs.
4. Expand tracking and reporting of volunteer activity with the objective of motivating volunteers through rewards and recognition.
5. Introduce self-scheduling (multi-user access) capability via web-app and optimized concurrency protocols.
6. Enhance concurrency through deliberate locking and optimized workflows. Currently, the application relies heavily upon InnoDB's default behavior, and each action applies shared or exclusive locks until commit is achieved. InnoDB is ACID compliant, but further optimization or trade-offs may be desirable, particularly if the application is to become multi-user friendly in the future.
7. Further optimize performance by adding additional indexes after usage patterns are established.
8. Add more quickviews that support common requests from users.
