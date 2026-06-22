import { LightningElement,wire } from 'lwc';
import getArticles from '@salesforce/apex/tetpracticepaperlwccontroller.getArticles';
export default class TETPracticePaper4Parent extends LightningElement {

    articles=[];
    totalResults;
    selectedAuthor=['Yoo'];
    selectedNewsSource=['Aaj'];
    selectedDate = ['12323'];
    selectedCategory;
    categories=['Home','Business','Entertainment','General','Health','Science','Sports','Technology'];
    // @wire(getArticles) wiredArticles({error,data}){
    //     if(data){
    //         console.log(JSON.stringify(data));
    //         console.log(data.totalResults);
    //         this.articles=data.articles;
    //         this.totalResults = data.totalResults;
    //     }
    // }

    handleActive(event){
        const category = event.target.label;
        console.log(event.target.label);

        switch(category){
            case "Home":
                selectedCategory = "home";
                break;
            case "Business":
                this.selectedCategory = "business";
                break;
            case "Entertainment":
                this.selectedCategory = "entertainment";
                break;
            case "General":
                this.selectedCategory = "general";
                break;
            case "Health":
                selectedCategory = "health";
                break;
            case "Science":
                this.selectedCategory = "science";
                break;
            case "Sports":
                this.selectedCategory = "sports";
                break;
            case "Technology":
                this.selectedCategory = "technology";
                break;
            default:

        }
    }

}