public class EnviarContratoBotUseCase {

    Account conta;
    ContractRepository contractRepo;
    AttachmentRepository attachmentRepo;

    public final String CONTATO_MONTREAL = System.label.emailContatoMontreal;
    private final String ASSUNTO_EMAIL = '[Montreal Viagens] Segunda via de Contrato';
    private static final String APPLICATION_PDF = 'application/pdf';

    public EnviarContratoBotUseCase(Account conta) {
        this.conta = conta;
        this.contractRepo = new ContractRepository();
        this.attachmentRepo = new AttachmentRepository();
    }

    public Boolean executar() {
        List<Contract> contratos = this.contractRepo.obterContratosAtivosDa(this.conta);

        List<Attachment> anexos = this.attachmentRepo.obterPor(getContratosIds(contratos), APPLICATION_PDF);

        if(anexos.isEmpty()) {
            return false;
        }

        return enviarEmail(anexos);
    }

    private List<String> getContratosIds(List<Contract> contratos) {
        List<String> contratosIds = new List<String>();

        for(Contract contrato : contratos) {
            contratosIds.add(contrato.Id);
        }

        return contratosIds;
    }

    private Boolean enviarEmail(List<Attachment> anexos) {
        Email email = new Email(ASSUNTO_EMAIL,
                                montarHtmlDeEnvio(this.conta.Name.substringBefore(' ')),
                                new List<String>{this.conta.Email__c},
                                CONTATO_MONTREAL,
                                this.conta.Id);

        for(Attachment anexo : anexos) {
            email.montarAnexo(anexo.Body, anexo.Name, anexo.ContentType, false);
        }

        return email.enviar();
    }

    private String montarHtmlDeEnvio(String primeiroNome) {
        return ' <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="width: 15%;"></td> <td style="width: 70%;"> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="background-color: rgb(255, 0, 0); width: 100%;"> <div style="text-align:center"><img alt="Logo Motreal" src="https://montrealviagens--dev1--sdoc.visualforce.com/servlet/servlet.ImageServer?id=0150500000057CHAAY&amp;oid=00D050000008qtFEAQ" /></div> </td> </tr> </tbody> </table> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="width: 993px;"><span style="font-size:13pt;"><span style="font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;"><span style="font-family:arial;"><span style="font-family:arial;"><span style="color:#000000;"><span style="font-family:arial;"><span style="color:#000000;"><br />Olá,&nbsp;<strong>'+primeiroNome+'</strong>!</span></span></span></span></span></span></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Conforme solicitado, segue em anexo o(s) contrato(s) de plano(s) ativo(s) conosco.<br></br> Caso queria obter acesso ao contrato de planos inativos, por favor entre em contato com nossa central de atendimento. <br></br> <br /></span></span></span></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Obrigado!<br />Montreal Viagens</span></span></span></span></td> </tr> <tr> <td style="width: 993px;"><br /><span style="font-size:8pt;">Itens importante sobre sua assinatura:<br />O inteiro teor do regulamento geral de utilização do seu Plano de Hospedagem, encontra-se disponível no<br /> link:&nbsp;https://www.viagensmontreal.com/como-funciona. O Regulamento contém todas as informações necessárias para a<br /> plena utilização da sua Assinatura, sobretudo no que tange à:<br /> direitos e deveres do Cliente; renovação automática; cancelamento; prazo de utilização da das diárias e; marcação das<br /> reservas.<br /> Pagamento:&nbsp;A assinatura Montreal Viagens é anual, com pagamento parcelado em 12 vezes mensais, conforme<br /> descriminado acima. Debitaremos o valor da parcela todo mês, no meio de pagamento escolhido.<br /> Renovação:&nbsp;As assinaturas possuem renovação automática a cada ano.<br /> Validade:&nbsp;As diárias terão validade de 12 meses para utilização a contar da data de início do contrato. Caso renove sua<br /> assinatura, as diárias passarão a ter validade de 24 meses.<br /> Utilização:&nbsp;As diárias já poderão ser utilizadas logo após o pagamento da 3ª parcela.<br /> Taxa de Adesão:&nbsp;Em contrapartida à isenção da Taxa de Adesão concedida, o cliente ficará sujeito ao cumprimento do<br /> prazo de permanência mínima de 12 (doze) meses, período no qual não poderá cancelar o plano contratado, sob pena de<br /> multa de até o valor da Taxa de Adesão.</span></td> </tr> <tr> <td style="background-color: rgb(221, 221, 221); width: 100%;"> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>Enviado por Montreal Viagens</strong></span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">MONTREAL - HOTÉIS VIAGENS E TURISMO S.A. CNPJ 02.703.809/0001-05 SMAS, Área 6580, Trecho 1, ParkShopping</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">Corporate Torre 1, 3° andar -Guará, Brasília - DF, 71219-900</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>https://www.viagensmontreal.com/</strong></span></span></span></td> </tr> </tbody> </table> </td> </tr> </tbody> </table> </td> <td style="width: 15%;"> </td> </tr> </tbody></table> ';
    }
}