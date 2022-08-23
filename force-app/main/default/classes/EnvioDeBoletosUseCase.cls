public class EnvioDeBoletosUseCase {
    private final String ID_EXTERNO_DO_ASSUNTO = IdExternoDeAdministracaodeAssuntos.EMISSAO_DE_BOLETO;

    private CaseFactory fabricaDeCaso;

    private AccountRepository repositorioDeConta;
    private StaticResourceRepository repositorioDeRecursoEstatico;

    private CaseRepository repositorioDeCaso;
    private AdministracaodeAssuntosRepository repositorioDeAssunto;

    private EmailDeBoletosFacade emailDeBoletosFacade;
    private ReemissaoDeCobrancaAbertaVindiFacade reemissaoDeCobrancaAbertaVindiFacade;

    private CobrancaParaBoletoMapper mapeadorDeCobrancaParaBoleto;

    public EnvioDeBoletosUseCase () {
        fabricaDeCaso = new CaseFactory();

        repositorioDeConta = new AccountRepository();
        repositorioDeRecursoEstatico = new StaticResourceRepository();

        repositorioDeCaso = new CaseRepository();
        repositorioDeAssunto = new AdministracaodeAssuntosRepository();

        emailDeBoletosFacade = new EmailDeBoletosFacade(repositorioDeRecursoEstatico);
        reemissaoDeCobrancaAbertaVindiFacade = new ReemissaoDeCobrancaAbertaVindiFacade();

        mapeadorDeCobrancaParaBoleto = new CobrancaParaBoletoMapper();
    }

    private void enviarCobrancasAbertasPorEmail (Account conta) {
        List<CobrancaVindiCallout.Charge> cobrancas = reemissaoDeCobrancaAbertaVindiFacade.reemitirPeloIdDoCliente(conta.Id_Vindi__c);

        List<EmailDeBoletos.Boleto> boletos = mapeadorDeCobrancaParaBoleto.mapear(cobrancas);

        Boolean emailEnviadoComSucesso = emailDeBoletosFacade.enviarParaConta(conta, boletos);

        if (!emailEnviadoComSucesso) {
            throw new EmailNaoEnviadoException('Não foi possível enviar o e-mail de boletos.');
        }
    }

    private void criarCasoDeEmissaoDeBoleto (String idDaConta, String idDoProtocolo) {
        Administracao_de_Assuntos__c assunto = repositorioDeAssunto.obterPorIdExterno(ID_EXTERNO_DO_ASSUNTO);
        
        if (assunto == null) {
            throw new AssuntoNaoEncontradoException('Não foi possível encontrar o assunto de emissão de boleto.');
        }

        Case caso = fabricaDeCaso.criarCasoDeAtendimento(idDaConta, idDoProtocolo, assunto.Id);

        try {
            repositorioDeCaso.cadastrar(caso);
        } catch (DmlException e) {
            throw new CasoNaoInseridoException('Não foi possível inserir o caso de reemissão de boleto.', e);
        }
    }

    public void executar (String idDaConta, String idDoProtocolo) {
        Account conta = repositorioDeConta.obterPorId(idDaConta);

        if (conta == null) {
            throw new ContaNaoEncontradaException('A conta `' + idDaConta + '` não foi encontrada.');
        }

        if (conta.Id_Vindi__c == null) {
            throw new ContaSemIdVindiException('O Id Vindi da conta está nulo.');
        }

        if (conta.Email__c == null) {
            throw new ContaSemEmailException('O e-mail da conta está nulo.');
        }

        enviarCobrancasAbertasPorEmail(conta);

        if (idDoProtocolo == null) {
            return;
        }

        criarCasoDeEmissaoDeBoleto(idDaConta, idDoProtocolo);
    }

    class CobrancaParaBoletoMapper {
        public List<EmailDeBoletos.Boleto> mapear (List<CobrancaVindiCallout.Charge> cobrancas) {
            List<EmailDeBoletos.Boleto> boletos = new List<EmailDeBoletos.Boleto>();

            for (CobrancaVindiCallout.Charge cobranca : cobrancas) {
                EmailDeBoletos.Boleto boleto = new EmailDeBoletos.Boleto();
    
                boleto.url = cobranca.print_url;
                boleto.valor = cobranca.amount;
                boleto.dataDeVencimento = cobranca.due_at;
    
                boletos.add(boleto);
            }
    
            return boletos;
        }
    }

    class ContaNaoEncontradaException extends Exception {}
    class ContaSemIdVindiException extends Exception {}
    class ContaSemEmailException extends Exception {}
    class EmailNaoEnviadoException extends Exception {}
    class AssuntoNaoEncontradoException extends Exception {}
    class CasoNaoInseridoException extends Exception {}
}