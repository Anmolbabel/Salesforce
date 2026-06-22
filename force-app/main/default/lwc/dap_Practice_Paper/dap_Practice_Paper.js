import { LightningElement,wire } from "lwc";
import method1 from '@salesforce/apex/WireController.method1'
export default class Dap_Practice_Paper extends LightningElement {
  handleClick() {}
  @wire (method1) wired;
}