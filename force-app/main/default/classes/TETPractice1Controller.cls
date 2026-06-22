public with sharing class TETPractice1Controller {
    @AuraEnabled(cacheable=true)
    public static List<Object> getRecords(Id recordId){
        ObjectDetailsWrapper o =new ObjectDetailsWrapper();
        SObjectType objectName = recordId.getSObjectType();
        List<FieldDefinition> fieldDefinitions = [SELECT EntityDefinition.QualifiedApiName , QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName!=null and IsNameField = TRUE];
        Map<String,String> objectMap = new Map<String,String>();
        for(FieldDefinition fieldDef : fieldDefinitions) {
            objectMap.put(fieldDef.EntityDefinition.QualifiedApiName, fieldDef.QualifiedApiName);
        }
        
        List<Map<String, Object>> childObjects = new List<Map<String, object>>();
        List<Schema.ChildRelationship> childRelationships = objectName.getDescribe().getChildRelationships();
        
        for(Schema.ChildRelationship childRel : childRelationships) {
            if(childRel.getRelationshipName() != null) {
                string nameField = objectMap.get(childRel.getChildSObject().getDescribe().getName());
                string childObjectName = childRel.getChildSObject().getDescribe().getName();
                string relnName = childRel.getRelationshipName();
                System.debug('childRel.getField(): ' + childRel.getField());
                Map<String, Object> childObject = new Map<String, Object>();
                childObject.put('Name', relnName);
                childObject.put('NameField', nameField);
                childObject.put('ChildObjectName', childObjectName);
                if(nameField != null) {
                    
                    string query='SELECT Id,' + nameField + ' FROM ' + childObjectName + ' WHERE ' + childRel.getField() + ' = \'' + recordId + '\'';
                    System.debug('Query: ' + query);
                    try{
                        List<Sobject> childRecords = Database.query(query);
                        
                        if(!childRecords.isEmpty()) {
                            childObject.put('Records', childRecords);
                            childObjects.add(childObject);
                        }
                    }
                    catch(Exception e) {
                        System.debug('Error executing query: ' + e.getMessage());
                    }
                }
            }
        }

        List<Object> l1 = new List<Object>();
        Map<String, List<Map<String, Object>>> childRecordMap = new  Map<String, List<Map<String, Object>>>();
        childRecordMap.put('childRecords',childObjects);
        Map<Map<String,String>, Map<String, List<Map<String, Object>>>> returnMap = new  Map<Map<String,String>, Map<String, List<Map<String, Object>>>>();
        Map<String,String> parentMap = new Map<String,String>();
        parentMap.put('parentName',String.valueOf(objectName));
        l1.add(parentMap);
        l1.add(childRecordMap);
        returnMap.put(parentMap,childRecordMap);
        
        return l1;
    }


    public class ObjectDetailsWrapper{
        String ObjectName;
        List<Map<String,Object>> ChildRelation;
    }
}