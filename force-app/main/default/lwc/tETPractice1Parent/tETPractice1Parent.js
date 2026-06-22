import { LightningElement,api,wire } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import getRecord from '@salesforce/apex/TETPractice1Controller.getRecords';

export default class TETPractice1Parent extends NavigationMixin(LightningElement) {

    @api recordId;
    objectName;
    baseUrl;
    activeSections;
    allSections=[];
    objectRecords=[];
    urlMap={};
    @wire(getRecord, {recordId : '$recordId'}) wiredRecords({error,data}){
        if(data){
            console.log("Data ---> " + JSON.stringify(data));
            data.forEach(element => {
                if(element.parentName){
                    this.objectName=element.parentName;
                    console.log("ObjectName --> " + this.objectName);
                }

                if(element.childRecords){
                    this.objectRecords=JSON.parse(JSON.stringify(element.childRecords));
                    this.objectRecords.forEach(element3=>{
                        this.allSections = [...this.allSections,element3.ChildObjectName];
                        element3.Records.forEach(element2 => {
                            element2.Name = element2[element3.NameField];
                            element2.url = this.baseUrl + '/' + element2.Id;
                            this.urlMap[element2.Id] = element2.url;
                        });
                    })
                    console.log("ObjectRecords ---> " + JSON.stringify(this.objectRecords));
                }
            });
        }else{
            console.log("Error  -----> " + error);
        }
    };
    connectedCallback(){
        this.baseUrl=window.location.origin;
        console.log("Record Id  --->   " + this.recordId);
    }

    handleExpand(){
        this.activeSections = this.allSections;
    }

    handleSectionToggle(event) {
        this.activeSections = event.detail.openSections;
    }

    handleCopyLink(event){
        navigator.clipboard.writeText(this.urlMap[event.target.value]);
    }

    handleEdit(event){
        console.log(JSON.stringify(event.target.dataset));
        console.log(JSON.stringify(event.target.value));
        console.log("edit");
        this[NavigationMixin.Navigate]({
         type: 'standard__recordPage',
         attributes: {
             recordId:event.target.value,
             objectApiName: event.target.dataset.object,
             actionName: 'edit'
         }
     });
    }

    handleView(event){
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: event.target.value,
                actionName: 'list'
            },
            state: {       
                filterName: 'Recent' 
            }
        });
    }
}