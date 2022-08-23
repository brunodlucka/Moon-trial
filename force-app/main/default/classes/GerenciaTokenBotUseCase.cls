public class GerenciaTokenBotUseCase {
    Contact contato;
    Integer tokenGerado;
    Integer tokenDigitado;
    Datetime horaCriacaoToken;
    Resultado resultado;

    public final String ASSUNTO_EMAIL = System.label.assuntoVerificacaoConta;
    public final String CONTATO_MONTREAL = System.label.emailContatoMontreal;

    public GerenciaTokenBotUseCase(Contact contato) {
        this.contato = contato;
        this.resultado = new Resultado();
    }

    public GerenciaTokenBotUseCase(Contact contato, Integer tokenGerado, Integer tokenDigitado, Datetime horaCriacaoToken) {
        this.contato = contato;
        this.tokenGerado = tokenGerado;
        this.tokenDigitado = tokenDigitado;
        this.horaCriacaoToken = horaCriacaoToken;
        this.resultado = new Resultado();
    }

    public Resultado gerar() {
        this.resultado.token = gerarCodigoValidacao();
        this.resultado.horaCriacaoToken = Datetime.now();

        Boolean enviadoComSucesso = enviarEmailVerificacao();
        if(!enviadoComSucesso) {
            this.resultado.token = null;
            this.resultado.horaCriacaoToken = null;
        }

        return this.resultado;
    }

    private Integer gerarCodigoValidacao() {
        String tokenString = String.valueOf(Integer.valueOf(Math.random() * 1000000));
        tokenString = tokenString.length() < 6 ? tokenString + '0' : tokenString;

        return Integer.valueOf(tokenString);
    }

    private Boolean enviarEmailVerificacao() {
        return new Email(ASSUNTO_EMAIL, montarHtmlDeEnvio(), new List<String> {this.contato.Email}, CONTATO_MONTREAL, this.contato.AccountId).enviar();
    }

    private String montarHtmlDeEnvio() {
        return '<table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="width: 15%;"></td> <td style="width: 70%;"> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="background-color: rgb(255, 0, 0); width: 100%;"> <div style="text-align:center"><img alt="Logo Motreal" src="https://montrealviagens--dev1--sdoc.visualforce.com/servlet/servlet.ImageServer?id=0150500000057CHAAY&amp;oid=00D050000008qtFEAQ" /></div> </td> </tr> </tbody> </table> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="width: 993px;"><span style="font-size:13pt; text-align: center;"><span style="font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;font-style:normal;font-variant-ligatures:normal;font-variant-caps:normal;font-weight:400;letter-spacing:normal;orphans:2;text-align:start;text-indent:0px;text-transform:none;white-space:normal;widows:2;word-spacing:0px;-webkit-text-stroke-width:0px;text-decoration-thickness:initial;text-decoration-style:initial;"><span style="font-family:arial;"><span style="font-family:arial;"><span style="color:#000000;"><span style="font-family:arial;"><span style="color:#000000;"><br /> Olá,&nbsp;<strong>'+this.contato.FirstName+'</strong>!</span></span></span></span></span></span></span> </td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt; text-align: center;"></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt; text-align: center;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Recebemos sua mensagem e segue abaixo o <b>Código de Verificação</b> para continuarmos nosso atendimento:<br/><br><b>'+this.resultado.token+'</b><br/><br>Este código de verificação expira em <b>5 minutos!</b> <br><br> </span></span></span></span> </td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt; text-align: center;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;"> Caso tenha alguma dúvida, entre em contato conosco pelo telefone <b>0800 610 3311,</b>&nbsp; pelo <b> Portal do Cliente no site </b>ou no <b>App Montreal Viagens.</b> </td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"></span></td> </tr> <tr> <td style="width: 993px;"><span style="font-size:13pt;"><span style="background:white;"><span style="color:#222222;"><span style="font-family:arial,sans-serif;">Obrigado!<br /> Montreal Viagens</span></span></span></span></td> </tr> <tr> <td style="width: 993px;"><br /> <span style="font-size:8pt;">Itens importante sobre sua assinatura:<br /> O inteiro teor do regulamento geral de utilização do seu Plano de Hospedagem, encontra-se disponível no<br /> link:&nbsp;https://www.viagensmontreal.com/como-funciona. O Regulamento contém todas as informações necessárias para a<br /> plena utilização da sua Assinatura, sobretudo no que tange à:<br /> direitos e deveres do Cliente; renovação automática; cancelamento; prazo de utilização da das diárias e; marcação das<br /> reservas.<br /> Pagamento:&nbsp;A assinatura Montreal Viagens é anual, com pagamento parcelado em 12 vezes mensais, conforme<br /> descriminado acima. Debitaremos o valor da parcela todo mês, no meio de pagamento escolhido.<br /> Renovação:&nbsp;As assinaturas possuem renovação automática a cada ano.<br /> Validade:&nbsp;As diárias terão validade de 12 meses para utilização a contar da data de início do contrato. Caso renove sua<br /> assinatura, as diárias passarão a ter validade de 24 meses.<br /> Utilização:&nbsp;As diárias já poderão ser utilizadas logo após o pagamento da 3ª parcela.<br /> Taxa de Adesão:&nbsp;Em contrapartida à isenção da Taxa de Adesão concedida, o cliente ficará sujeito ao cumprimento do<br /> prazo de permanência mínima de 12 (doze) meses, período no qual não poderá cancelar o plano contratado, sob pena de<br /> multa de até o valor da Taxa de Adesão.</span></td> </tr> <tr> <td style="background-color: rgb(221, 221, 221); width: 100%;"> <table border="0" cellpadding="1" cellspacing="1" style="width: 100%;"> <tbody> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>Enviado por Montreal Viagens</strong></span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">MONTREAL - HOTÉIS VIAGENS E TURISMO S.A. CNPJ 02.703.809/0001-05 SMAS, Área 6580, Trecho 1, ParkShopping</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;">Corporate Torre 1, 3° andar -Guará, Brasília - DF, 71219-900</span></span></span></td> </tr> <tr> <td style="text-align: center;"><span style="font-size:9pt;"><span style="font-family:tahoma,geneva,sans-serif;"><span style="color:#808080;"><strong>https://www.viagensmontreal.com/</strong></span></span></span></td> </tr> </tbody> </table> </td> </tr> </tbody> </table> </td> <td style="width: 15%;"></td> </tr> </tbody></table>';
    }

    public Resultado validar() {
        if(!isDuracaoTokenValida()) {
            this.resultado.isTokenExpirado = true;
            return this.resultado;
        }

        if(isTokenValido()) {
            this.resultado.isTokenValido = true;
        }
        else {
            this.resultado.isTokenValido = false;
        }

        return this.resultado;
    }

    public Boolean isTokenValido() {return isTokenDigitadoCorreto() && isDuracaoTokenValida();}

    private Boolean isTokenDigitadoCorreto() {return this.tokenGerado == this.tokenDigitado;}

    private Boolean isDuracaoTokenValida() {
        return Datetime.now() < this.horaCriacaoToken.addMinutes(ConfiguracaoEmpresaUtils.obterMinutosValidadeToken());
    }

    public class Resultado {
        public Integer token;
        public Datetime horaCriacaoToken;
        public Boolean isTokenValido;
        public Boolean isTokenExpirado = false;
    }
}