import { api, LightningElement, track } from "lwc";

export default class InputComSugestaoReserva extends LightningElement {
    isListening = false;

    searchResults;
    // @track selectedSearchResult;
    /**
     * @typedef {Object} Hospede
     * @property {string} Name - Nome do hóspede.
     * @property {string|null} DataNascimento - Data de nascimento no formato "YYYY-MM-DD" (pode ser null).
     * @property {string|null} Cpf - CPF do hóspede.
     * @property {string} ContactId - ID do contato.
     * @property {string|null} TelefoneContato - Telefone de contato.
     */

    /** @type {Hospede[]} */
    @api hospedesNaConta;

    @api quartoIndex;
    @api tarifaIndex;
    @api hospedeIndex;

    @api callback;
    @track selectedValue = ''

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
            pickListOption.Name.toLowerCase().includes(lower)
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
        const selectedValue = event.currentTarget.dataset.name;
        const foundSearchResult = this.hospedesNaConta.find(
            (pickListOption) => pickListOption.Name === selectedValue
        )
        this.selectedValue = foundSearchResult.Name;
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

        this.searchResults = this.hospedesNaConta.filter(i=>
            i.Name.toLowerCase().includes(this.selectedValue.toLowerCase()||'')
        )
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
