public class ExtratoDiariasUseCase {

    Id recordId;
    Date dataInicio;
    Date dataFim;
    AccountRepository accountRepo;
    SubscriptionRepository subRepo;
    List<Id> recordsIds; // lista de ids que será passada para a controller da visualforce
    String primeiroNome;
    List<String> destinatarios;
    String idSetSaveAsActivity;

    public final String ASSUNTO_EMAIL = System.label.assuntoExtratoDiarias;
    public final String CONTATO_MONTREAL = System.label.emailContatoMontreal;
    public static final String NOME_ARQUIVO = 'montreal-extrato-diarias.pdf';
    public static final String TIPO_CONTEUDO = 'application/pdf';
    public static final String CONTA = 'Account';

    public ExtratoDiariasUseCase(Id recordId, Date dataInicio, Date dataFim) {
        this.recordId = recordId;
        this.dataInicio = dataInicio;
        this.dataFim = dataFim;
        this.accountRepo = new AccountRepository();
        this.subRepo = new SubscriptionRepository();
        this.recordsIds = new List<Id>();
        this.destinatarios = new List<String>();
    }

    public ExtratoDiariasUseCase() {
        this.accountRepo = new AccountRepository();
        this.subRepo = new SubscriptionRepository();
        this.recordsIds = new List<Id>();
        this.destinatarios = new List<String>();
    }

    public String gerarExtrato() {
        this.recordsIds.add(this.recordId);
        String tipoOperacao = isSobjectTypeConta() ? ExtratoDiariasPdfController.DIARIAS_DA_CONTA : ExtratoDiariasPdfController.ASSINATURA;

        return EncodingUtil.base64Encode(montarPagina(tipoOperacao));
    }

    private Blob montarPagina(String tipoOperacao) {
        PageReference pageRef = Page.ExtratoDiariasPdf;
        pageRef.getParameters().put('tipoOperacao', tipoOperacao);
        pageRef.getParameters().put('recordsIds', JSON.serialize(this.recordsIds));
        pageRef.getParameters().put('dataInicio', String.valueOf(this.dataInicio));
        pageRef.getParameters().put('dataFim', String.valueOf(this.dataFim));

        return !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');
    }

    public Boolean enviarEmail() {
        String tipoOperacao;

        if(isSobjectTypeConta()) {
            Account conta = this.accountRepo.obterPorId(this.recordId);
            preencherInformacoesDeEnvioPara(conta);
            this.recordsIds.add(conta.Id);
            tipoOperacao = ExtratoDiariasPdfController.DIARIAS_DA_CONTA;
        }
        else {
            SBQQ__Subscription__c sub = this.subRepo.obterPorId(this.recordId);
            preencherInformacoesDeEnvioPara(sub);
            this.recordsIds.add(sub.id);
            tipoOperacao = ExtratoDiariasPdfController.ASSINATURA;
        }

       return realizarEnvio(tipoOperacao);
    }

    // Método específico para o Chatbot da Montreal
    public Boolean enviarDiariasDeTodasAsAssinaturasAtivasDa(Account conta) {
        getAssinaturasIds(conta);
        preencherInformacoesDeEnvioPara(conta);

        return realizarEnvio(ExtratoDiariasPdfController.ASSINATURAS_ATIVAS);
    }

    // Método específico para o Chatbot da Montreal
    public Boolean enviarDiariasDeUmaAssinatura(Id subId) {
        SBQQ__Subscription__c sub = this.subRepo.obterPorId(subId);
        preencherInformacoesDeEnvioPara(sub);
        this.recordsIds.add(subId);

        return realizarEnvio(ExtratoDiariasPdfController.ASSINATURA_UNICA_CHATBOT);
    }

    private String getSobjectType() {
        return this.recordId.getSObjectType().getDescribe().getName();
    }

    private Boolean isSobjectTypeConta() {return getSobjectType() == CONTA;}

    private void preencherInformacoesDeEnvioPara(Account conta) {
        this.primeiroNome = conta.Name.substringBefore(' ');
        this.destinatarios.add(conta.Email__c);
        this.idSetSaveAsActivity = conta.Id;
    }

    private void preencherInformacoesDeEnvioPara(SBQQ__Subscription__c sub) {
        this.primeiroNome = sub.SBQQ__Account__r.Name.substringBefore(' ');
        this.destinatarios.add(sub.SBQQ__Account__r.Email__c);
        this.idSetSaveAsActivity = sub.SBQQ__Account__c;
    }

    private Boolean realizarEnvio(String tipoOperacao) {
        Email email = new Email(ASSUNTO_EMAIL, montarHtmlDeEnvio(), this.destinatarios, CONTATO_MONTREAL, this.idSetSaveAsActivity);
        email.montarAnexo(montarPagina(tipoOperacao), NOME_ARQUIVO, TIPO_CONTEUDO, false);

        return email.enviar();
    }

    private void getAssinaturasIds(Account conta) {
        List<SBQQ__Subscription__c> subs = this.subRepo.obterPor(conta.Id);
        for(SBQQ__Subscription__c sub : subs) {
            this.recordsIds.add(sub.Id);
        }
    }

    private String montarHtmlDeEnvio() {
        return '<table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"><tbody><tr><td style="width: 15%;"></td><td style="width: 70%;"><table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"><tbody><tr><td style="background-color: rgb(255, 0, 0); width: 100%;"><div style="text-align:center"><img alt="Logo Motreal" src="https://montrealviagens--dev1--sdoc.visualforce.com/servlet/servlet.ImageServer?id=0150500000057CHAAY&amp;oid=00D050000008qtFEAQ" /></div></td></tr></tbody></table><table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"><tbody><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;"><span style="font-family:arial;"><span style="font-family:arial;"><span style="color:#000000;"><span style="font-family:arial;"><span style="color:#000000;"><br />Olá,&nbsp;<strong>'+this.primeiroNome+'</strong>!</span></span></span></span></span></span></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Conforme solicitado, segue em anexo seu extrato de diárias.<br></br> <br /></span></span></span></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;"></span></span><strong><span style="font-family:arial,sans-serif;">Haa... caso precise falar conosco, você pode resolver tudo pelo&nbsp;<a href="https://api.whatsapp.com/send?1=pt_BR&amp;phone=5561996863311">WhatsApp</a></span></strong><span style="color:#222222;"><span style="font-family:arial,sans-serif;"><br /><br />Reserve seu hotel, compre mais diárias, esclareça dúvidas ou resolva assuntos financeiros com mais agilidade. Salve nosso número (61) 99686-3311 e quando precisar é só enviar um Zap.</span></span></span></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"></span></td></tr><tr><td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Obrigado!<br />Montreal Viagens</span></span></span></span></td></tr><tr><td style="width: 993px;"><br /><span style="font-size:8pt;">Itens importante sobre sua assinatura:<br />O inteiro teor do regulamento geral de utilização do seu Plano de Hospedagem, encontra-se disponível no<br /> link:&nbsp;https://www.viagensmontreal.com/como-funciona. O Regulamento contém todas as informações necessárias para a<br /> plena utilização da sua Assinatura, sobretudo no que tange à:<br /> direitos e deveres do Cliente; renovação automática; cancelamento; prazo de utilização da das diárias e; marcação das<br /> reservas.<br /> Pagamento:&nbsp;A assinatura Montreal Viagens é anual, com pagamento parcelado em 12 vezes mensais, conforme<br /> descriminado acima. Debitaremos o valor da parcela todo mês, no meio de pagamento escolhido.<br /> Renovação:&nbsp;As assinaturas possuem renovação automática a cada ano.<br /> Validade:&nbsp;As diárias terão validade de 12 meses para utilização a contar da data de início do contrato. Caso renove sua<br /> assinatura, as diárias passarão a ter validade de 24 meses.<br /> Utilização:&nbsp;As diárias já poderão ser utilizadas logo após o pagamento da 3ª parcela.<br /> Taxa de Adesão:&nbsp;Em contrapartida à isenção da Taxa de Adesão concedida, o cliente ficará sujeito ao cumprimento do<br /> prazo de permanência mínima de 12 (doze) meses, período no qual não poderá cancelar o plano contratado, sob pena de<br /> multa de até o valor da Taxa de Adesão.</span></td> </tr> <tr> <td style="background-color: rgb(221, 221, 221); width: 100%;"> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>Enviado por Montreal Viagens</strong></span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">MONTREAL - HOTÉIS VIAGENS E TURISMO S.A. CNPJ 02.703.809/0001-05 SMAS, Área 6580, Trecho 1, ParkShopping</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">Corporate Torre 1, 3° andar -Guará, Brasília - DF, 71219-900</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>https://www.viagensmontreal.com/</strong></span></span></span></td> </tr> </tbody> </table> </td> </tr> </tbody> </table> </td> <td style="width: 15%;"> </td> </tr> </tbody></table>';
    }
}