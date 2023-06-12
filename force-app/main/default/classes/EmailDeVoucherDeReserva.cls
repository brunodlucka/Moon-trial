public class EmailDeVoucherDeReserva {
    private ResgateWrapper reserva;
    private StaticResourceRepository staticResourceRepo;
    private Boolean alteracaoReserva;

    private final String NOME_MODELO_EMAIL_RESERVA = 'ModeloDoEmailDeReserva';
    
    public EmailDeVoucherDeReserva(ResgateWrapper reserva) {
        this(reserva, false);
    }

    public EmailDeVoucherDeReserva(ResgateWrapper reserva, Boolean alteracaoReserva) {
        this.reserva = reserva;
        this.staticResourceRepo = new StaticResourceRepository();
        this.alteracaoReserva = alteracaoReserva;
    }

    public Boolean enviar() {
        Email email = new Email(
            obterAssuntoDoEmail(),
            montarCorpo(),
            new String[] {obterEmailDaConta()},
            obterRemetende(),
            obterIdDaConta()
        );

        email.montarAnexo(
            montarPagina(),
            obterNomeDoArquivo(),
            obterTipoDoConteudo(),
            false
        );

        return email.enviar();
    }

    private Blob montarPagina() {
        PageReference pageRef = Page.VoucherReservaPdf;
        pageRef.getParameters().put('reservaId', obterIdDoResgate());

        return !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');
    }

    @TestVisible
    private String montarCorpo() {
        StaticResource modelo = this.staticResourceRepo.obterPeloNome(NOME_MODELO_EMAIL_RESERVA);

        return String.format(converterModeloEmString(modelo), new List<String> {
            obterPrimeiroNomeDaConta(),
            obterNumeroDaReserva(),
            obterNomeDoHotel(),
            obterCidadeDoHotel(),
            obterEstadoDoHotel(),
            obterStatusDaReserva(),
            obterDataDeCheckIn(),
            obterDataDeCheckOut()
        });
    }

    private String converterModeloEmString(StaticResource modelo) {return modelo.Body.toString();}
    private String obterPrimeiroNomeDaConta() {return this.reserva.obterPrimeiroNomeDaConta();}
    private String obterIdDaConta() {return this.reserva.obterIdDaConta();}
    private String obterEmailDaConta() {return this.reserva.obterEmailDaConta();}
    private String obterNumeroDaReserva() {return this.reserva.obterNumeroDaReserva();}
    private String obterIdDoResgate() {return this.reserva.obterIdDoResgate();}
    private String obterNomeDoHotel() {return this.reserva.obterNomeDoHotel();}
    private String obterCidadeDoHotel() {return this.reserva.obterCidadeDoHotel();}
    private String obterEstadoDoHotel() {return this.reserva.obterEstadoDoHotel();}
    private String obterDataDeCheckIn() {return this.reserva.obterDataDeCheckIn();}
    private String obterDataDeCheckOut() {return this.reserva.obterDataDeCheckOut();}
    private String obterNomeDoArquivo() {return System.label.nomeArquivoVoucherReserva.replace('{numeroDaReserva}', obterNumeroDaReserva());}
    private String obterTipoDoConteudo() {return 'application/pdf';}
    private String obterRemetende() {return ConfiguracaoEmpresaUtils.obterRemetente();}
    private String obterStatusDaReserva() {
        if (this.alteracaoReserva){
            return 'alterada';
        }
        return this.reserva.obterStatusDaReservaParaEnvioDeEmail();
    }

    private String obterAssuntoDoEmail() { 
        return String.format(System.label.assuntoEmailReserva, new List<String> {
            obterStatusDaReserva(),
            obterNumeroDaReserva()
        });
    }

}