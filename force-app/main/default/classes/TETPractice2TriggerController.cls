public class TETPractice2TriggerController {
	
    public static void setDefaultValuesForOrder(List<Order__c> orders){
        for(Order__c o : orders){
            o.Order_Status__c = 'Pending';
        }
    }
    
    public static void updateWarehouseLocation(List<Part__c> oldParts, Map<Id,Part__c> newPartsMap){
        Set<Id> warehouses = new Set<Id>();
        
        if(oldParts != null){
            for(Part__c oldPart : oldParts){
                if(oldPart != null){
                    if(oldPart.Warehouse__c != newPartsMap.get(oldPart.Id).Warehouse__c){
                        warehouses.add(newPartsMap.get(oldPart.Id).Warehouse__c);
                        System.debug(warehouses);
                    }
                }
            }
        }else{
            System.debug(newPartsMap);
        	for(Part__c newPart : newPartsMap.Values()){
                System.debug(newPart);
                warehouses.add(newPart.Warehouse__c);
        	}    
        }
        
        if(!warehouses.isEmpty()){
			Map<Id,Warehouse__c> warehousesMap = new Map<Id,Warehouse__c>([SELECT Id,Location__c FROM Warehouse__c WHERE Id IN :warehouses]);
            for(Part__c part : newPartsMap.Values()){
                System.debug(warehousesMap.get(part.Warehouse__c));
                part.Warehouse_Location__c = warehousesMap.get(part.Warehouse__c).Location__c;
            }
        }
    }
    
    
    public static void updateStockQuantityOnChangesInPartOrder(Map<Id,PartOrder__c> oldPartOrdersMap, List<PartOrder__c> newPartOrders){
        
        Set<Id> partsId = new Set<Id>();
        Decimal changeInQuanity = 0;
        Decimal updatedQuantiy = 0;
        if(!oldPartOrdersMap.Values().isEmpty()){
            for(PartOrder__c p : newPartOrders){
                if(p.Quantity__c != oldPartOrdersMap.get(p.Id).Quantity__c){
					if(p.Part__c != null){
                    	partsId.add(p.Part__c);
                	}
                }
            }
        }else{
            for(PartOrder__c p : newPartOrders){
                if(p.Part__c != null){
                    partsId.add(p.Part__c);
                }
            }
        }
        
        if(!partsId.isEmpty()){
           Map<Id,Part__c> parts =  new Map<Id,Part__c>([SELECT Id,Stock_Quantity__c FROM Part__c WHERE Id IN: partsId]);
            for(PartOrder__c p : newPartOrders){
                if(p.Quantity__c != oldPartOrdersMap.get(p.Id).Quantity__c){
                 	if(parts.get(p.Part__c) != null){
                    	parts.get(p.Part__c).Stock_Quantity__c -= oldPartOrdersMap.get(p.Id).Quantity__c;
                        parts.get(p.Part__c).Stock_Quantity__c += p.Quantity__c;
                	}   
                }else{
                    if(parts.get(p.Part__c) != null){
                        parts.get(p.Part__c).Stock_Quantity__c += p.Quantity__c;
                	} 
                }
            }
            
            update parts.Values();
        }
        
        
        
    }
    
    
}