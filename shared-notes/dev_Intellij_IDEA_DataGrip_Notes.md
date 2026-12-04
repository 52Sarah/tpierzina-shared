# Intellij IDEA/DataGrip Notes

## scopes
```
### Non-Generated Source Files
file[policy-management*]:*/&&!file[policy-management.*]:java/com/group1001/onyx/policy_management/server/gen//*&&!file[policy-management.*]:kotlin/com/group1001/onyx/policy_management/server/genk//*

### Non-Generated Main Files
(file[smart-payables-connector]:*/||file[smart-payables-connector.*.main]:*/)&&!file[smart-payables-connector.server.main]:java/com/group1001/onyx/smart_payables_connector/server/gen//*&&!file[smart-payables-connector.server.main]:kotlin/com/group1001/onyx/smart_payables_connector/server/genk//*
(file[policy-management]:*/||file[policy-management.*.main]:*/)&&!file[policy-management.server.main]:java/com/group1001/onyx/policy_management/server/gen//*&&!file[policy-management.server.main]:kotlin/com/group1001/onyx/policy_management/server/genk//*

### Main Files
file[onyx-workflow-tracker]:*/||file[onyx-workflow-tracker.*.main]:*/
file[onyx-zendesk-connector]:*/||file[onyx-zendesk-connector.*.main]:*/
file[policy-management]:*/||file[policy-management.*.main]:*/
file[smart-payables-connector]:*/||file[smart-payables-connector.*.main]:*/

### Non-Main Files
file[smart-payables-connector]:*/||(file[smart-payables-connector.*]:*/&&!file[smart-payables-connector.*.main]:*/)
file[policy-management]:*/||(file[policy-management.*]:*/&&!file[policy-management.*.main]:*/)

### ITest Files
file[smart-payables-connector.server.integrationTest]:*/
file[policy-management.server.integrationTest]:*/

### Generated Source Files
file[smart-payables-connector.server.main]:kotlin/com/group1001/onyx/smart_payables_connector/server/genk//*||file[smart-payables-connector.server.main]:java/com/group1001/onyx/smart_payables_connector/server/gen//*
file[policy-management.server.main]:kotlin/com/group1001/onyx/policy_management/server/genk//*||file[policy-management.server.main]:java/com/group1001/onyx/policy_management/server/gen//*
```

## schemas: SF: onyx-policy-management
```
DL_ONYX_DEV_DB:POLICY_MANAGEMENT_PUBLIC|DL_ONYX_PROD_DB:POLICY_MANAGEMENT_PUBLIC|DL_ONYX_RC_DB:POLICY_MANAGEMENT_PUBLIC|DL_ONYX_TEST_DB:POLICY_MANAGEMENT_PUBLIC|GB_ONYX_DEV_DB:POLICY_MANAGEMENT_PUBLIC|GB_ONYX_PROD_DB:POLICY_MANAGEMENT_PUBLIC|GB_ONYX_RC_DB:POLICY_MANAGEMENT_PUBLIC|GB_ONYX_TEST_DB:POLICY_MANAGEMENT_PUBLIC

DL_ONYX_DEV_DB:*|DL_ONYX_PROD_DB:*|DL_ONYX_RC_DB:*|DL_ONYX_TEST_DB:*|GB_ONYX_DEV_DB:*|GB_ONYX_PROD_DB:*|GB_ONYX_RC_DB:*|GB_ONYX_TEST_DB:*
```
## schemas: pg | ci
```
policy_management:*|smart_payables_connector:*
policy_management:*|smart_payables_connector:ci,develop,dlic_main,dlic_prod,dlic_release,dlic_test,dlic_testing,gb_dev,gb_prod,gb_release,gb_test

policy_management:{ci.*|dev.*|dl.+|gb.+}|smart_payables_connector:{ci.*|dev.*|dl.+|gb.+}

policy_management:{ci.*,{ci.*\
dev.*\
dl.+\
gb.+}
|smart_payables_connector:{ci.*,{ci.*\
dev.*\
dl.+\
gb.+}

```