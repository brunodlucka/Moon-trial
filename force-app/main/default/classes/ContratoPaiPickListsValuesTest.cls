@isTest public class ContratoPaiPickListsValuesTest {
    @isTest static void acertarConstantestTest(){      
        System.assertEquals('033-101-240', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.BOLETO, ''));
        System.assertEquals('CIELO', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.CARTAO_CREDITO, ''));
        System.assertEquals('341-DA-240', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.DEBITO_CONTA, ContratoPaiPickListsValues.ITAU));
        System.assertEquals('237-DA-150', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.DEBITO_CONTA, ContratoPaiPickListsValues.BRADESCO));
        System.assertEquals('104-150-DA', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.DEBITO_CONTA, ContratoPaiPickListsValues.CAIXA));
        System.assertEquals('070-DA-BRB', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.DEBITO_CONTA, ContratoPaiPickListsValues.BANCO_DE_BRASILIA));
        System.assertEquals('FEB-150-DA', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.DEBITO_CONTA, ContratoPaiPickListsValues.SANTANDER));
        System.assertEquals('001-150-DA', ContratoPaiPickListsValues.getCodigoOperacao(ContratoPaiPickListsValues.DEBITO_CONTA, ContratoPaiPickListsValues.BANCO_DO_BRASIL));
    }
}