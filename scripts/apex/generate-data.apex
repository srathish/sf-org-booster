/*
 * Org Booster — bulk demo-data generator.
 *
 * Creates realistic, related records across standard + custom objects so a
 * scratch org or developer org resembles a real customer org.
 *
 * Run:
 *   sf apex run -f scripts/apex/generate-data.apex -o <org-alias>
 *
 * Every Account is tagged with the TAG prefix so scripts/apex/cleanup.apex can
 * remove everything this created. Re-running adds another batch.
 */

final String TAG = 'OB-'; // marker prefix on Account names
final Integer ACCOUNTS = 25;
final Integer CONTACTS_PER_ACCT = 4;
final Integer OPPS_PER_ACCT = 3;
final Integer PROJECTS_PER_ACCT = 2;
final Integer TASKS_PER_PROJECT = 5;

final List<String> INDUSTRIES = new List<String>{
    'Technology', 'Financial Services', 'Healthcare', 'Retail', 'Manufacturing', 'Energy'
};
final List<String> CITIES = new List<String>{
    'New York', 'San Francisco', 'Chicago', 'Austin', 'Boston', 'Seattle'
};
final List<String> FIRST_NAMES = new List<String>{
    'Ava', 'Liam', 'Maya', 'Noah', 'Priya', 'Diego', 'Sofia', 'Kenji', 'Zara', 'Owen'
};
final List<String> LAST_NAMES = new List<String>{
    'Chen', 'Patel', 'Garcia', 'Okafor', 'Nguyen', 'Silva', 'Kim', 'Rossi', 'Ahmed', 'Walsh'
};
final List<String> PLANS = new List<String>{ 'Free', 'Starter', 'Growth', 'Enterprise' };
final List<String> PROJ_STATUS = new List<String>{ 'Not Started', 'In Progress', 'On Hold', 'Complete' };
final List<String> HEALTH = new List<String>{ 'Green', 'Yellow', 'Red' };
final List<String> TASK_STATUS = new List<String>{ 'Open', 'In Progress', 'Done' };
final List<String> SUB_STATUS = new List<String>{ 'Active', 'Trial', 'Churned' };
final List<String> OPP_STAGES = new List<String>{ 'Prospecting', 'Negotiation/Review', 'Closed Won' };

final Date TODAY = Date.today();

// 1. Accounts
List<Account> accounts = new List<Account>();
for (Integer i = 0; i < ACCOUNTS; i++) {
    accounts.add(new Account(
        Name = TAG + 'Account ' + String.valueOf(i + 1).leftPad(3, '0'),
        Industry = INDUSTRIES[Math.mod(i, INDUSTRIES.size())],
        BillingCity = CITIES[Math.mod(i, CITIES.size())],
        BillingCountry = 'United States',
        NumberOfEmployees = 50 + Math.mod(i * 137, 6000)
    ));
}
insert accounts;

// 2. Children of Account: Contacts, Opportunities, Projects, Subscriptions
List<Contact> contacts = new List<Contact>();
List<Opportunity> opps = new List<Opportunity>();
List<Project__c> projects = new List<Project__c>();
List<Subscription__c> subs = new List<Subscription__c>();

for (Integer a = 0; a < accounts.size(); a++) {
    Account acct = accounts[a];

    for (Integer c = 0; c < CONTACTS_PER_ACCT; c++) {
        String fn = FIRST_NAMES[Math.mod(a * 7 + c, FIRST_NAMES.size())];
        String ln = LAST_NAMES[Math.mod(a * 3 + c, LAST_NAMES.size())];
        contacts.add(new Contact(
            FirstName = fn,
            LastName = ln,
            Email = fn.toLowerCase() + '.' + ln.toLowerCase() + a + c + '@example.com',
            Title = (c == 0 ? 'VP' : 'Manager'),
            AccountId = acct.Id
        ));
    }

    for (Integer o = 0; o < OPPS_PER_ACCT; o++) {
        opps.add(new Opportunity(
            Name = acct.Name + ' - Opp ' + (o + 1),
            AccountId = acct.Id,
            StageName = OPP_STAGES[Math.mod(o, OPP_STAGES.size())],
            Amount = 10000 + Math.mod(a * o * 1000 + 5000, 200000),
            CloseDate = TODAY.addDays(Math.mod(a * o * 7, 120))
        ));
    }

    for (Integer p = 0; p < PROJECTS_PER_ACCT; p++) {
        projects.add(new Project__c(
            Name = acct.Name + ' Project ' + (p + 1),
            Account__c = acct.Id,
            Status__c = PROJ_STATUS[Math.mod(a + p, PROJ_STATUS.size())],
            Health__c = HEALTH[Math.mod(a * (p + 1), HEALTH.size())],
            Start_Date__c = TODAY.addDays(-Math.mod(a * 13, 180)),
            Target_End_Date__c = TODAY.addDays(Math.mod(a * 11 + 30, 180)),
            Budget__c = 25000 + Math.mod(a * (p + 1) * 5000, 300000)
        ));
    }

    subs.add(new Subscription__c(
        Name = acct.Name + ' Subscription',
        Account__c = acct.Id,
        Plan__c = PLANS[Math.mod(a, PLANS.size())],
        Seats__c = 10 + Math.mod(a * 17, 500),
        ARR__c = 5000 + Math.mod(a * 9000, 400000),
        Status__c = SUB_STATUS[Math.mod(a, SUB_STATUS.size())],
        Renewal_Date__c = TODAY.addDays(Math.mod(a * 23, 365))
    ));
}
insert contacts;
insert opps;
insert projects;
insert subs;

// 3. Tasks (master-detail children of Project)
List<Project_Task__c> tasks = new List<Project_Task__c>();
for (Integer p = 0; p < projects.size(); p++) {
    Project__c proj = projects[p];
    for (Integer t = 0; t < TASKS_PER_PROJECT; t++) {
        tasks.add(new Project_Task__c(
            Name = 'Task ' + (t + 1),
            Project__c = proj.Id,
            Status__c = TASK_STATUS[Math.mod(p + t, TASK_STATUS.size())],
            Due_Date__c = TODAY.addDays(Math.mod(p * t + 5, 90)),
            Effort_Hours__c = 1 + Math.mod(p * t, 40)
        ));
    }
}
insert tasks;

System.debug(LoggingLevel.INFO, '=== Org Booster complete ===');
System.debug(LoggingLevel.INFO, 'Accounts:      ' + accounts.size());
System.debug(LoggingLevel.INFO, 'Contacts:      ' + contacts.size());
System.debug(LoggingLevel.INFO, 'Opportunities: ' + opps.size());
System.debug(LoggingLevel.INFO, 'Projects:      ' + projects.size());
System.debug(LoggingLevel.INFO, 'Subscriptions: ' + subs.size());
System.debug(LoggingLevel.INFO, 'Project Tasks: ' + tasks.size());
