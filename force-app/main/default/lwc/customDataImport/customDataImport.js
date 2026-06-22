import {LightningElement, track} from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import PARSER from '@salesforce/resourceUrl/PapaParse';
export default class CustomDataImport extends LightningElement {
    parserInitialized = false;
    @track rows;
    loading;
    renderedCallback() {
        if(!this.parserInitialized){
            loadScript(this, PARSER)
                .then(() => {
                    this.parserInitialized = true;
                })
                .catch(error => console.error(error));
        }
    }

    columns = [
        { label: 'First Name', fieldName: 'FNAME' },
        { label: 'Last Name', fieldName: 'LNAME' },
        { label: 'Email', fieldName: 'EMAIL' },
        { label: 'Phone', fieldName: 'CELL' },
    ];

    handleChange(event){
        if(event.target.files.length > 0){
            const file = event.target.files[0];
            console.log(file);
            this.loading = false;
            Papa.parse(file, {
                quoteChar: '"',
                header: 'true',
                complete: (results) => {
                    this.rows = results.data;
                    this.rows.splice(this.rows.findIndex(row=> row.FNAME == ''),1);
                    console.log(JSON.stringify(results.data));
                    this.loading = true;
                },
                error: (error) => {
                    //console.error(error);
                    this.loading = false;
                }
            });

            //console.log(JSON.stringify(this.rows));
        }
    }
}