import { LightningElement, wire } from 'lwc';
import fetchAccountData from '@salesforce/apex/PP2.getAccountData';
import getSearchData from '@salesforce/apex/PP2.getSearchData';
import { deleteRecord } from 'lightning/uiRecordApi';

export default class Pp2Mainscreen extends LightningElement {
    gridColumns = [
        { label: 'Account Name', fieldName: 'Name' },
        { label: 'Billing State/Province', fieldName: 'BillingState' },
        { label: 'Billing City', fieldName: 'BillingCity' },
        { label: 'Email', fieldName: 'Company_Email__c' },
        {
            type: 'button',
            fieldName: 'Email',
            typeAttributes: {
                iconName: '',
                name: 'sample',
                title: 'testtet',
                label: 'testtet',
                alternativeText: 'Example',
                variant: 'brand',
            },
            cellAttributes:{class:{fieldName:'showButton__c'} }
        },
        {
            type: 'action', fieldName: 'account', typeAttributes: {
                rowActions: [
                    { label: 'Add Contact', name: 'addContact' },
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' },
                ]
            },
            cellAttributes:{class:{fieldName:'isAction__c'} }
    
        }
    ];

    wiredData;
    gridData;
    @wire(fetchAccountData) fetchedData(result) {
        this.wiredData = result;
        const { data, error } = result;
        if (data) {
            console.log("AccountData ----> " + JSON.stringify(data));
            this.gridData = data.map(item => ({
                ...item,
                _children: item.Contacts,

            }));
            console.log("Grid data----> " + JSON.stringify(this.gridData));
        }
        if (error) {
            console.log(error.message);
        }
    }

    state = '';
    city = '';
    email = '';

    handleStateInput(e) {
        console.log(e);
        this.state = e.target.value;

    }
    handleCityInput(e) {
        console.log(e);
        this.city = e.target.value;

    }
    handleEmailInput(e) {
        console.log(e);
        this.email = e.target.value;

    }

    handleSearch() {
        getSearchData({ state: this.state, city: this.city, email: this.email }).then(result => {
            console.log('👉👉👉', result);
            this.gridData = result.map(item => ({
                ...item,
                _children: item.Contacts,

            }));
        }).catch(e => console.log(e.message));
    }

    isEdit = false;
    recordId;
    handleRowActions(e) {
        console.log(e);
        let actionName = e.detail.action;
        this.recordId = e.detail.dataset.recordid;
        if (actionName == 'edit') {
            this.isEdit = true
        }
        else if (actionName == 'delete') {
            deleteRecord(this.recordId);
            console.log('delete success');
        }
    }
}