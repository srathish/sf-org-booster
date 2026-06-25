/*
 * Org Booster — remove everything generate-data.apex created.
 *
 * Run:
 *   sf apex run -f scripts/apex/cleanup.apex -o <org-alias>
 *
 * Deletes only records tied to TAG-prefixed Accounts. Deleting Projects cascades
 * their Tasks (master-detail); deleting Accounts cascades Contacts + Opportunities.
 */

final String TAG = 'OB-';
final String PATTERN = TAG + '%';

delete [SELECT Id FROM Subscription__c WHERE Account__r.Name LIKE :PATTERN];
delete [SELECT Id FROM Project__c WHERE Account__r.Name LIKE :PATTERN]; // cascades Project_Task__c
delete [SELECT Id FROM Account WHERE Name LIKE :PATTERN];               // cascades Contacts + Opportunities

System.debug(LoggingLevel.INFO, '=== Org Booster cleanup complete ===');
