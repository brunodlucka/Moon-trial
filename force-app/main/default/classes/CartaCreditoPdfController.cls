public class CartaCreditoPdfController {
	public Carta_de_Credito__c carta{get;set;}
    
    public Boolean renderizar{get;set;}
    public String rodapeData{get;set;}

    /* DADOS CREDOR */
    public String nome{get;set;}
    public String cpf{get;set;}
    public String rua{get;set;}
    public String cidade{get;set;}
    public String estado{get;set;}
    public String cep{get;set;}
    public String codigoCliente{get;set;}
    public String celularFormatado{get;set;}

    /* DADOS CARTA */
    public Decimal valorDisponivel{get;set;}
    public Date dataEmissao{get;set;}
    public Date dataValidade{get;set;}

    public CartaCreditoPdfController (){
        Date hoje = date.today();
        rodapeData = Label.txtRodapeDataCartaCredito;
        Id cartaCreditoId = System.currentPageReference().getParameters().get('cartaCreditoId');
        carta = new CartaDeCreditoRepository().obterPorId(cartaCreditoId);

        // DADOS CREDOR
        nome = carta.Conta__r.Name;
        cpf = carta.Conta__r.Numero_do_Documento_2__c;
        rua = carta.Conta__r.BillingStreet;
        cidade = carta.Conta__r.BillingCity;
        estado = carta.Conta__r.BillingState;
        cep = carta.Conta__r.BillingPostalCode;
        codigoCliente = carta.Conta__r.Id_Vindi__c;
        celularFormatado = string.format('({0}) {1}-{2}', 
                                         New List<Object>{carta.Conta__r.celular__c.substring(0,2),
                                                          carta.Conta__r.celular__c.substring(2,7),
                                                          carta.Conta__r.celular__c.substring(7,11)});

        // DADOS CARTA
        valorDisponivel = carta.Valor_disponivel__c;
        dataEmissao = carta.Data_de_emissao__c;
        dataValidade = carta.Data_de_validade__c;

        renderizar = carta.Valor_disponivel__c > 0 ? true : false;
        rodapeData = rodapeData.replace('{dia}', String.valueOf(hoje.day()));
        rodapeData = rodapeData.replace('{mes}', mesPorExtenso(hoje.month()));
        rodapeData = rodapeData.replace('{ano}', String.valueOf(hoje.year()));
    }

    public String mesPorExtenso(Integer numeroMes){
        String mesExtenso;
        switch on numeroMes {
            when 1 {
                mesExtenso = 'Janeiro';
            }
            when 2 {
                mesExtenso = 'Fevereiro';
            }
            when 3 {
                mesExtenso = 'Março';
            }
            when 4 {
                mesExtenso = 'Abril';
            }
            when 5 {
                mesExtenso = 'Maio';
            }
            when 6 {
                mesExtenso = 'Junho';
            }
            when 7 {
                mesExtenso = 'Julho';
            }
            when 8 {
                mesExtenso = 'Agosto';
            }
            when 9 {
                mesExtenso = 'Setembro';
            }
            when 10 {
                mesExtenso = 'Outubro';
            }
            when 11 {
                mesExtenso = 'Novembro';
            }
            when 12 {
                mesExtenso = 'Dezembro';
            }
        }
        return mesExtenso;
    }
}