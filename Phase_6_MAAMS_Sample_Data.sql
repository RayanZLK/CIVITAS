-- MAAMS Phase 6 sample data | Run after Phase_6_MAAMS_DDL.sql
-- PostgreSQL generate_series is used to create realistic repeatable test data.
INSERT INTO Business(business_id,business_name,industry,email,phone,website,registration_date,business_status)
SELECT i, (ARRAY['Northstar Retail','BluePeak Logistics','Cedar Health','BrightPath Education','UrbanNest Properties','Silverline Finance','FreshCart Foods','Vertex Manufacturing','CloudNine Travel','GreenField Energy'])[((i-1)%10)+1]||' '||LPAD(i::text,2,'0'),
(ARRAY['Retail','Logistics','Healthcare','Education','Real Estate','Finance','Food','Manufacturing','Travel','Energy'])[((i-1)%10)+1], 'contact'||i||'@example.com','+92-300-'||LPAD((1000000+i)::text,7,'0'),'https://business'||i||'.example.com',CURRENT_DATE-(i*13),CASE WHEN i%13=0 THEN 'On Hold' WHEN i%9=0 THEN 'Inactive' ELSE 'Active' END FROM generate_series(1,50) g(i);
INSERT INTO BusinessContact(contact_id,business_id,full_name,job_title,email,phone,is_primary)
SELECT i,i,(ARRAY['Ayesha Khan','Ali Raza','Sara Ahmed','Usman Malik','Hira Shah','Hamza Iqbal','Noor Fatima','Zain Abbas'])[((i-1)%8)+1],(ARRAY['Operations Manager','IT Manager','Business Owner','Automation Lead'])[((i-1)%4)+1],'person'||i||'@example.com','+92-301-'||LPAD((2000000+i)::text,7,'0'),TRUE FROM generate_series(1,50) g(i);
INSERT INTO ServiceCategory(category_id,category_name,description) VALUES
(1,'Customer Support','Automated customer support'),(2,'Marketing','Lead and marketing automation'),(3,'Sales','Sales follow-up and CRM'),(4,'Operations','Internal process automation'),(5,'Finance','Invoice and payment processing'),(6,'Human Resources','Recruitment and employee processes'),(7,'Data Management','Data transfer and reporting'),(8,'Scheduling','Calendar and appointment automation');
INSERT INTO AutomationService(service_id,category_id,service_name,description,service_status,created_date)
SELECT i,((i-1)%8)+1,(ARRAY['AI Support Assistant','Lead Follow-up Flow','Invoice Reader','Appointment Scheduler','CRM Data Sync','Email Classification','Report Generator','Recruitment Sorter','Order Status Assistant','Feedback Analyzer'])[((i-1)%10)+1]||' '||LPAD(i::text,2,'0'),'Automation service for routine business tasks.',CASE WHEN i=40 THEN 'Unavailable' ELSE 'Available' END,CURRENT_DATE-i*11 FROM generate_series(1,40) g(i);
INSERT INTO Deployment(deployment_id,business_id,service_id,deployment_date,deployment_status,end_date)
SELECT i,i,((i-1)%39)+1,CURRENT_DATE-i*5,CASE WHEN i%17=0 THEN 'Paused' WHEN i%23=0 THEN 'Completed' ELSE 'Active' END,CASE WHEN i%23=0 THEN CURRENT_DATE-i*5+20 ELSE NULL END FROM generate_series(1,50) g(i);
INSERT INTO DeploymentConfiguration(deployment_id,config_name,config_value,last_updated)
SELECT d.deployment_id,c.n,c.v,CURRENT_TIMESTAMP-(d.deployment_id||' days')::interval FROM Deployment d CROSS JOIN (VALUES('language','English'),('timezone','Asia/Karachi'),('notification_email','alerts@example.com')) c(n,v);
INSERT INTO Workflow(workflow_id,deployment_id,workflow_name,description,workflow_status)
SELECT i,((i-1)/2)+1,CASE WHEN i%2=0 THEN 'Follow-up Workflow' ELSE 'Primary Processing Workflow' END,'Workflow for a business automation process.',CASE WHEN i%11=0 THEN 'Paused' ELSE 'Active' END FROM generate_series(1,100) g(i);
INSERT INTO WorkflowStep(workflow_id,step_number,step_name,action_description)
SELECT w.workflow_id,s.n,(ARRAY['Receive Request','Validate Data','Process Information','Send Result'])[s.n],'Step '||s.n||' in the workflow.' FROM Workflow w CROSS JOIN generate_series(1,3) s(n);
INSERT INTO AutomationTrigger(trigger_id,deployment_id,trigger_name,trigger_type,trigger_condition,trigger_status)
SELECT d.deployment_id*2-1,d.deployment_id,'Daily Schedule','Schedule','Runs once each business day',TRUE FROM Deployment d UNION ALL
SELECT d.deployment_id*2,d.deployment_id,'New Request Webhook','Webhook','Runs when a new request arrives',TRUE FROM Deployment d;
INSERT INTO Integration(integration_id,integration_name,platform_type,description) VALUES
(1,'Google Sheets','Productivity','Spreadsheet data exchange'),(2,'Microsoft Outlook','Email','Email and calendar integration'),(3,'HubSpot CRM','CRM','Customer relationship management'),(4,'Salesforce','CRM','Sales and customer records'),(5,'Slack','Communication','Team notifications'),(6,'WhatsApp Business','Messaging','Customer messaging'),(7,'Shopify','E-commerce','Online store orders'),(8,'QuickBooks','Accounting','Accounting and invoice records'),(9,'Google Calendar','Scheduling','Appointment scheduling'),(10,'PostgreSQL','Database','Relational data storage');
INSERT INTO DeploymentIntegration(deployment_id,integration_id,connection_status,connected_date)
SELECT d.deployment_id,x.i,CASE WHEN (d.deployment_id+x.i)%9=0 THEN 'Pending' ELSE 'Connected' END,CURRENT_DATE-((d.deployment_id+x.i)%100) FROM Deployment d CROSS JOIN LATERAL (SELECT ((d.deployment_id-1)%10)+1 i UNION ALL SELECT (d.deployment_id%10)+1) x;
INSERT INTO AutomationExecution(execution_id,deployment_id,trigger_id,start_time,completion_time,execution_status,tasks_processed)
SELECT i,((i-1)%50)+1,CASE WHEN i%7=0 THEN NULL ELSE (((((i-1)%50)+1)-1)*2)+CASE WHEN i%2=0 THEN 1 ELSE 2 END END,
CURRENT_TIMESTAMP-(i||' minutes')::interval,CURRENT_TIMESTAMP-(i||' minutes')::interval+((i%8)+1)*INTERVAL '1 minute',CASE WHEN i%10=0 THEN 'Failed' WHEN i%17=0 THEN 'Cancelled' ELSE 'Successful' END,(i*7)%85 FROM generate_series(1,600) g(i);
INSERT INTO ExecutionLog(log_id,execution_id,log_time,log_level,log_message)
SELECT (e.execution_id-1)*2+n,e.execution_id,e.start_time+n*20*INTERVAL '1 second',CASE WHEN e.execution_status='Failed' AND n=2 THEN 'ERROR' WHEN n=1 THEN 'INFO' ELSE 'DEBUG' END,CASE WHEN e.execution_status='Failed' AND n=2 THEN 'Execution failed while processing a task.' WHEN n=1 THEN 'Execution started successfully.' ELSE 'Execution step completed.' END FROM AutomationExecution e CROSS JOIN generate_series(1,2) x(n);
INSERT INTO ExecutionError(error_id,execution_id,error_type,error_message,error_time,resolution_status)
SELECT ROW_NUMBER() OVER(ORDER BY execution_id),execution_id,CASE WHEN execution_id%20=0 THEN 'ConnectionError' ELSE 'ProcessingError' END,'Sample failure: external request could not be completed.',completion_time,CASE WHEN execution_id%30=0 THEN 'Resolved' ELSE 'Unresolved' END FROM AutomationExecution WHERE execution_status='Failed';
INSERT INTO PerformanceMetric(metric_id,execution_id,metric_name,metric_value,recorded_at)
SELECT (e.execution_id-1)*2+m.n,e.execution_id,CASE WHEN m.n=1 THEN 'Execution Duration Seconds' ELSE 'Tasks Processed' END,CASE WHEN m.n=1 THEN EXTRACT(EPOCH FROM (e.completion_time-e.start_time)) ELSE e.tasks_processed END,e.completion_time FROM AutomationExecution e CROSS JOIN generate_series(1,2) m(n);
-- Reset identity sequences after explicit IDs.
SELECT setval(pg_get_serial_sequence('business','business_id'),(SELECT MAX(business_id) FROM Business));
SELECT setval(pg_get_serial_sequence('businesscontact','contact_id'),(SELECT MAX(contact_id) FROM BusinessContact));
SELECT setval(pg_get_serial_sequence('servicecategory','category_id'),(SELECT MAX(category_id) FROM ServiceCategory));
SELECT setval(pg_get_serial_sequence('automationservice','service_id'),(SELECT MAX(service_id) FROM AutomationService));
SELECT setval(pg_get_serial_sequence('deployment','deployment_id'),(SELECT MAX(deployment_id) FROM Deployment));
SELECT setval(pg_get_serial_sequence('workflow','workflow_id'),(SELECT MAX(workflow_id) FROM Workflow));
SELECT setval(pg_get_serial_sequence('automationtrigger','trigger_id'),(SELECT MAX(trigger_id) FROM AutomationTrigger));
SELECT setval(pg_get_serial_sequence('integration','integration_id'),(SELECT MAX(integration_id) FROM Integration));
SELECT setval(pg_get_serial_sequence('automationexecution','execution_id'),(SELECT MAX(execution_id) FROM AutomationExecution));
SELECT setval(pg_get_serial_sequence('executionlog','log_id'),(SELECT MAX(log_id) FROM ExecutionLog));
SELECT setval(pg_get_serial_sequence('executionerror','error_id'),(SELECT MAX(error_id) FROM ExecutionError));
SELECT setval(pg_get_serial_sequence('performancemetric','metric_id'),(SELECT MAX(metric_id) FROM PerformanceMetric));
-- Row-count proof: logs and metrics each contain 1,200 rows.
SELECT 'Business' table_name,COUNT(*) row_count FROM Business UNION ALL SELECT 'BusinessContact',COUNT(*) FROM BusinessContact UNION ALL SELECT 'ServiceCategory',COUNT(*) FROM ServiceCategory UNION ALL SELECT 'AutomationService',COUNT(*) FROM AutomationService UNION ALL SELECT 'Deployment',COUNT(*) FROM Deployment UNION ALL SELECT 'DeploymentConfiguration',COUNT(*) FROM DeploymentConfiguration UNION ALL SELECT 'Workflow',COUNT(*) FROM Workflow UNION ALL SELECT 'WorkflowStep',COUNT(*) FROM WorkflowStep UNION ALL SELECT 'AutomationTrigger',COUNT(*) FROM AutomationTrigger UNION ALL SELECT 'Integration',COUNT(*) FROM Integration UNION ALL SELECT 'DeploymentIntegration',COUNT(*) FROM DeploymentIntegration UNION ALL SELECT 'AutomationExecution',COUNT(*) FROM AutomationExecution UNION ALL SELECT 'ExecutionLog',COUNT(*) FROM ExecutionLog UNION ALL SELECT 'ExecutionError',COUNT(*) FROM ExecutionError UNION ALL SELECT 'PerformanceMetric',COUNT(*) FROM PerformanceMetric ORDER BY table_name;
