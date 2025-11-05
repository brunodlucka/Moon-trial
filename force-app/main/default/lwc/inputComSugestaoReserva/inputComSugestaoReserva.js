import { api, LightningElement, track } from "lwc";

export default class InputComSugestaoReserva extends LightningElement {
    isListening = false;

    pickListOrdered;
    searchResults;
    @track selectedSearchResult;
    @track typedValue = "";
    /**
     * @typedef {Object} Hospede
     * @property {string} Name - Nome do hóspede.
     * @property {string|null} DataNascimento - Data de nascimento no formato "YYYY-MM-DD" (pode ser null).
     * @property {string|null} Cpf - CPF do hóspede.
     * @property {string|null} ContactId - ID do contato.
     * @property {string|null} TelefoneContato - Telefone de contato.
     */

    /** @type {Hospede[]} */
    @api hospedesNaConta;

    @api quartoIndex;
    @api tarifaIndex;
    @api hospedeIndex;

    @api callback;
    @track selectedValue = ''

    connectedCallback() {
        this.pickListOrdered  = this.hospedesNaConta.map((pickListOption) => ({
            label: pickListOption.Name,
            value: pickListOption.ContactId
        }))
    }

    renderedCallback() {
        if (this.isListening) return;

        window.addEventListener("click", (event) => {
            this.hideDropdown(event);
        });
        this.isListening = true;
    }
    stopPropagation(event) {
        event.stopPropagation();
    }

    hideDropdown() {
        if (this.searchResults) {
            this.clearSearchResults();
        }
    }

    search(event) {
        const input = event.target.value;
        const lower = input.toLowerCase();
        this.selectedValue = input;
        const result = this.hospedesNaConta.filter((pickListOption) =>
            pickListOption.Name.toLowerCase().includes(input)
        );
        this.dispatchEvent(
            new CustomEvent("hospedechange", {
                detail: {
                    quartoIndex: this.quartoIndex,
                    tarifaIndex: this.tarifaIndex,
                    hospedeIndex: this.hospedeIndex,
                    selected:
                        result.length === 1 &&
                        result[0].Name.toLowerCase() === lower
                            ? result[0]
                            : {
                                  Name: input,
                                  ContactId: null,
                                  Cpf: null,
                                  DataNascimento: null,
                                  TelefoneContato: null
                              }
                }
            })
        );

        this.searchResults = result.length > 0 ? result : null;
    }

    selectSearchResult(event) {
        console.log('oii')

        const selectedValue = event.currentTarget.dataset.name;
        console.log(selectedValue)
        console.log(this.hospedesNaConta.map(i=>i.Name).join(', '))
        const foundSearchResult = this.hospedesNaConta.find(
            (pickListOption) => pickListOption.Name === selectedValue
        )
        console.log(`name: ${foundSearchResult.Name} contactId: ${foundSearchResult.ContactId} cpf: ${foundSearchResult.Cpf} dataNascimento: ${foundSearchResult.DataNascimento} telefoneContato: ${foundSearchResult.TelefoneContato}`)
        this.selectedSearchResult = foundSearchResult;
        this.selectedValue = this.selectedSearchResult.Name;
        this.dispatchEvent(new CustomEvent('hospedechange', {
            detail: {
                quartoIndex: this.quartoIndex,
                tarifaIndex: this.tarifaIndex,
                hospedeIndex: this.hospedeIndex,
                selected: foundSearchResult
            }
        }));

        this.clearSearchResults();
    }

    clearSearchResults() {
        this.searchResults = null;
    }

    showPickListOptions(event) {
        event.stopPropagation();

        if (!this.searchResults) {
            this.searchResults = this.pickListOrdered;
        }
    }
}
