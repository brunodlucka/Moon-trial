public class EmailExtratoFinanceiro {

    private List<String> destinatarios;
    ExtratoPdf extratoPdf;

    public static final String NOME_MODELO_EXTRATO_FINANCEIRO = 'ModeloDeEnvioDeExtratoFinaneiro';
    private String remetente = ConfiguracaoEmpresaUtils.obterRemetente();
    private String assunto = ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeExtratoFinanceiro();

    public EmailExtratoFinanceiro(ExtratoPdf extratoPdf) {
        this.extratoPdf = extratoPdf;
        this.destinatarios = new List<String>();
    }

    public void adicionarDestinatario (String destinatario) {
        this.destinatarios.add(destinatario);
    }

    public Boolean enviar() {
        Blob anexo = this.extratoPdf.montarAnexo();
        if (anexo.size() == 0) { throw new GenericException('Não foram encontradas faturas para essa conta.'); }

        Email email = new Email(
            this.assunto,
            this.extratoPdf.montarCorpo(),
            this.destinatarios,
            this.remetente,
            this.extratoPdf.obterIdDaConta());

        email.montarAnexo(
            this.extratoPdf.montarAnexo(),
            this.extratoPdf.obterNomeDoArquivo(),
            this.extratoPdf.obterTipoDoConteudo(),
            false);

        return email.enviar();
    }

    public class ExtratoPdf {
        Account conta;
        Date dataInicio;
        Date dataFim;
        StaticResourceRepository staticResourceRepo;

        public ExtratoPdf(Account conta) {
            this.conta = conta;
            this.staticResourceRepo = new StaticResourceRepository();
        }

        public ExtratoPdf(Account conta, Date dataInicio, Date dataFim) {
            this(conta);
            this.dataInicio = dataInicio;
            this.dataFim = dataFim;
        }

        public Blob montarAnexo() {
            PageReference pageRef = Page.ExtratoFinanceiroPdf;
            pageRef.getParameters().put('contaId', obterIdDaConta());
            pageRef.getParameters().put('nome', obterNomeDaConta());
            pageRef.getParameters().put('cpf', obterCpfDaConta());

            if ((this.dataInicio != null && this.dataFim == null) || (this.dataInicio == null && this.dataFim != null)) {
                throw new GenericException('Quando for utilizado filtro de data, deve ser informado a data ínicio e data fim');
            }

            if (this.dataInicio != null) {
                pageRef.getParameters().put('dataInicio', String.valueOf(this.dataInicio));
                pageRef.getParameters().put('dataFim', String.valueOf(this.dataFim));
            }

            return !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');
        }

        public String montarCorpo() {
            StaticResource modelo = this.staticResourceRepo.obterPeloNome(NOME_MODELO_EXTRATO_FINANCEIRO);

            return String.format(converterModeloEmString(modelo), new List<String>{obterPrimeiroNomeDaConta()});
        }

        public Id obterIdDaConta() {return this.conta.Id;}
        private String obterPrimeiroNomeDaConta() {return this.conta.Name.substringBefore(' ');}
        private String obterNomeDaConta() {return this.conta.Name;}
        private String obterCpfDaConta() {return this.conta.Numero_do_Documento_2__c;}
        private String converterModeloEmString(StaticResource modelo) {return modelo.Body.toString();}
        public String obterNomeDoArquivo() {return 'montreal-extrato-financeiro.pdf';}
        public String obterTipoDoConteudo() {return 'application/pdf';}
    }
}