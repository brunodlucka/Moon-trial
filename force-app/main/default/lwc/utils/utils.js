import { toastAviso } from 'c/showToast';

const cpfValido = (cpf) => {
    if (typeof cpf !== "string") return false
    cpf = cpf.replace(/[\s.-]*/igm, '')
    if (
        !cpf ||
        cpf.length != 11 ||
        cpf == "00000000000" ||
        cpf == "11111111111" ||
        cpf == "22222222222" ||
        cpf == "33333333333" ||
        cpf == "44444444444" ||
        cpf == "55555555555" ||
        cpf == "66666666666" ||
        cpf == "77777777777" ||
        cpf == "88888888888" ||
        cpf == "99999999999" 
    ) {
        return false
    }
    var soma = 0
    var resto
    for (var i = 1; i <= 9; i++) 
        soma = soma + parseInt(cpf.substring(i-1, i)) * (11 - i)
    resto = (soma * 10) % 11
    if ((resto == 10) || (resto == 11))  resto = 0
    if (resto != parseInt(cpf.substring(9, 10)) ) return false
    soma = 0
    for (var i = 1; i <= 10; i++) 
        soma = soma + parseInt(cpf.substring(i-1, i)) * (12 - i)
    resto = (soma * 10) % 11
    if ((resto == 10) || (resto == 11))  resto = 0
    if (resto != parseInt(cpf.substring(10, 11) ) ) return false
    return true
}

const obterMesAnoValidadeCartao = (data) => {
    let splitDate = data.split('-');
    return splitDate[1]+'/'+splitDate[0];
}


const tokenizarCartaoDeCredito = async (dadosPagina, spinner, eventDispatcher) => {
    try {
        spinner.mostrarSpinner = true;
        let body = JSON.stringify({
            "registry_code": dadosPagina.dadosCadastrais.cpf,
            "holder_name": dadosPagina.dadosPagamento.nomeTitularCartao,
            "card_expiration": obterMesAnoValidadeCartao(dadosPagina.dadosPagamento.validadeCartao), 
            "card_number":  dadosPagina.dadosPagamento.numeroCartao,
            "card_cvv": dadosPagina.dadosPagamento.codigoSegurancaCartao, 
            "payment_method_code": "credit_card",
            "payment_company_code": dadosPagina.dadosPagamento.bandeiraCartao 
        });

        let tokenBase64 = "Basic " + btoa(dadosPagina.chavePublicaVindi + ":");

        const response = await fetch(dadosPagina.endpointTokenizacao, {
            method: "POST",
            body : body,
            headers: {
                "Content-Type":"application/json",
                "Authorization": tokenBase64
            }
        });

        if(!response.ok) {
           throw response;
        }

        return await response.json();

    } catch (error) {
        spinner.mostrarSpinner = false;
        error.json()
        .then(body => { 
            let mensagemErro = "";
            if(body && body.errors) {
                body.errors.forEach(param => {

                   if(param.parameter == "payment_profile" || param.parameter == "payment_company_id") {
                       return;
                    }

                    if(param.parameter == "card_number") {
                        mensagemErro = 'Número do cartão: ' + param.message; 
                    } else if(param.parameter == "card_expiration") {
                        mensagemErro = 'Validade do cartão: ' + param.message; 
                    } else if(param.parameter == "payment_company_code") {
                        mensagemErro = param.message; 
                    }else{
                        mensagemErro = param.parameter + ' : ' + param.message;
                    }
                })
            }

            toastAviso(mensagemErro, eventDispatcher, error);
        })
    }
}

const converterParaFormatoAmericano = (date) => {
    var d = new Date(date),
        month = '' + (d.getMonth() + 1),
        day = '' + d.getDate(),
        year = d.getFullYear();

    if (month.length < 2) 
        month = '0' + month;
    if (day.length < 2) 
        day = '0' + day;

    return [year, month, day].join('-');
}

const converterParaFormatoBrasileiro = (date) => {
    return date.toLocaleString([], { weekday: 'short', year: 'numeric', month: 'short', day: 'numeric' });
}

const obterDataAtual = () => {
    let currentYear = new Date().getFullYear();
    let currentMonth = new Date().getMonth();
    let currentDay = new Date().getDate();
    let today = new Date(currentYear, currentMonth, currentDay);
    return today;
}

const addDays = (date, days) => {
    const copy = new Date(Number(date))
    copy.setDate(date.getDate() + days)
    return copy
}

const copyTextToClipboard = (content) => {
    // Create an input field with the minimum size and place in a not visible part of the screen
    let tempTextAreaField = document.createElement('textarea');
    tempTextAreaField.style = 'position:fixed;top:-5rem;height:1px;width:10px;';
    // Assign the content we want to copy to the clipboard to the temporary text area field
    tempTextAreaField.value = content;
    // Append it to the body of the page
    document.body.appendChild(tempTextAreaField);
    // Select the content of the temporary markup field
    tempTextAreaField.select();
    // Run the copy function to put the content to the clipboard
    document.execCommand('copy');
    // Remove the temporary element from the DOM as it is no longer needed
    tempTextAreaField.remove();
}

export {
    cpfValido,
    tokenizarCartaoDeCredito,
    obterDataAtual,
    converterParaFormatoAmericano,
    addDays,
    converterParaFormatoBrasileiro,
    copyTextToClipboard
}