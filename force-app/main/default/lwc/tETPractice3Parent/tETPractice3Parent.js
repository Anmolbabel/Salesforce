import { LightningElement,wire } from 'lwc';
import getRecords from '@salesforce/apex/TETPractice3LWCController.getRecords';
import getOppRecords from '@salesforce/apex/TETPractice3LWCController.getOppRecords';
import ChartJs from '@salesforce/resourceUrl/ChartJS';
import { loadScript } from 'lightning/platformResourceLoader';

export default class TETPractice3Parent extends LightningElement {
    chart;
    columns = [
    { label: 'Label', fieldName: 'Name' },
    { label: 'Status', fieldName: 'StageName',cellAttributes: { style: { fieldName: 'stageClass' }}},
    { label: 'ExpectedRevenue', fieldName: 'ExpectedRevenue'},
    { label: 'Earning', fieldName: 'Amount', type: 'currency' },
    { label: 'Profit/Loss', fieldName: 'percent',cellAttributes: { style: { fieldName: "revenueClass" }}},
];


    renderedCallback() {
        if (this.chart) {
            return; // Chart already initialized
        }
        // Load the Chart.js library
        loadScript(this, ChartJs)
            .then(() => {
                this.initializeChart();
            })
            .catch(error => {
                console.error('Error loading Chart.js:', error);
            });
    }

    initializeChart() {
        const ctx = this.template.querySelector('canvas').getContext('2d');
        this.chart = new Chart(ctx, {
            type: 'pie', // Define chart type (bar, line, pie, etc.)
            data: {
                labels: this.country,
                datasets: [
                    {
                        label: 'Sales Data',
                        data: this.countryData,
                        backgroundColor: 'rgba(75, 192, 192, 0.2)',
                        borderColor: 'rgba(75, 192, 192, 1)',
                        borderWidth: 1
                    }
                ]
            },
            options: {
                responsive: true,
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
    }

    data=[];
    country=[];
    countryData=[];
    @wire(getOppRecords) wiredData2({error,data}){
        if(data){
            console.log("Chart Data ----> "  +JSON.stringify(data));
            data.forEach(element=>{
                this.country = [...this.country,element.BillingCountry];
                this.countryData = [...this.countryData,element.expr0];
            })
            console.log(JSON.stringify(this.country));
            console.log(JSON.stringify(this.countryData));
            this.initializeChart();
        }else{
            console.log("Error ----> " + error);
        }
    }


    @wire(getRecords) wiredData({error,data}){
        //console.log(JSON.stringify(data));
        if(data){
            this.data = JSON.parse(JSON.stringify(data));
            this.data.forEach(element=>{
                if(element.StageName == "Closed Won"){
                    element.percent = (element.Amount/element.ExpectedRevenue) * 100;
                    element.revenueClass = 'color:lightseagreen;';
                    element.stageClass = 'border:solid;color:lightseagreen;border-radius:50px;';
                }else if(element.StageName == "Closed Lost"){
                    element.percent = 100;
                    element.revenueClass = 'color:red;';
                    element.stageClass = 'border:solid;color:red;border-radius:50px;';
                }else{
                    element.percent = 0;
                    element.revenueClass = 'color:yellow;';
                    element.stageClass = 'border:solid;color:yellow;border-radius:50px;';
                }
            })
            //console.log(JSON.stringify(this.data));
        }else{
            console.log("Error Occured While loading data");
        }
    }
}