/**
 * UseCase utilizada para interceptar requisições de cobrança cancelada da Vindi pelo Webhook.
 * Um caso de cobrança cancelada é criado se não existir caso de cobrança manual em aberto da fatura recebida.
 * Autor: Leonardo Barão
 * Data: 09/10/2023
 */
public class WebHookCobrancaCanceladaUseCase implements IWebHookActionUseCase {
    Log log;
    
    AccountRepository accountRepo;
    AdministracaodeAssuntosRepository admAssuntoRepo;
    ProtocoloRepository protoRepo;
    CaseRepository caseRepo;
    FilaRepository filaRepo;

    public WebHookCobrancaCanceladaUseCase() {
        this.log = new Log();
        this.accountRepo = new AccountRepository();
        this.admAssuntoRepo = new AdministracaodeAssuntosRepository();
        this.protoRepo = new ProtocoloRepository();
        this.caseRepo = new CaseRepository();
        this.filaRepo = new FilaRepository();
    }

    public void execute(WebHookData webHookdata) {
        Data data = (Data) JSON.deserialize(webHookData.event.data, Data.class);
        Account conta = obterContaComContatoPrincipal(data?.charge?.customer?.id);

        this.log.add(LogTipo.WEBHOOK_COBRANCA_CANCELADA, JSON.serialize(data), '');
        
        try {
            if (conta == null) { 
                throw new GenericException(String.format('Não foi possível identificar uma conta referente à fatura de id [{0}].', 
                                                            new List<String> { data?.charge?.customer?.id }));
            }
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(conta?.Id);
            this.log.salvar();
        }
    }

    private Account obterContaComContatoPrincipal(String idVindi) {
        return this.accountRepo.obterPorIdVindi(idVindi);
    }

    public class Data {
        public Charge charge { get; set; }
    }

    public class Customer {
        public String id { get; set; }
    }

    public class Charge {
        public String amount { get; set; }
        public PaymentMethod payment_method { get; set; }
        public Customer customer { get; set; }
        public Bill bill { get; set; }
        public Datetime due_at { get; set; }
    }

    public class Bill {
        public String id { get; set; }
    }

    public class PaymentMethod {
        public String public_name { get; set; }
    }
}