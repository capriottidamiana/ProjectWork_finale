import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class LoanCalculator extends LightningElement {
    @track capitale;
    @track tasso;
    @track durata;
    @track rataStimata;

    handleCapitaleChange(event) { this.capitale = parseFloat(event.target.value); }
    handleTassoChange(event) { this.tasso = parseFloat(event.target.value); }
    handleDurataChange(event) { this.durata = parseInt(event.target.value, 10); }

    calcolaRata() {
        if (!this.capitale || !this.tasso || !this.durata) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Errore di Validazione',
                    message: 'Tutti i campi sono obbligatori per eseguire la simulazione.',
                    variant: 'error'
                })
            );
            return;
        }

        const i = (this.tasso / 100) / 12;
        const n = this.durata;
        
        if (i === 0) {
            this.rataStimata = this.capitale / n;
        } else {
            this.rataStimata = this.capitale * (i * Math.pow(1 + i, n)) / (Math.pow(1 + i, n) - 1);
        }
    }
}