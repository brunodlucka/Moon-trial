public class EmailDeBoletos {
    public static final String FORMATO_DA_DATA_DE_VENCIMENTO = 'dd/MM/yyyy';
    
    private Corpo corpo;

    private List<String> destinatarios = new List<String>();

    private String remetente = ConfiguracaoEmpresaUtils.obterRemetente();
    private String assunto = ConfiguracaoEmpresaUtils.obterAssuntoDoEmailDeBoletos();

    public EmailDeBoletos (Corpo corpo) {
        this.corpo = corpo;
    }

    public String obterAssunto () {
        return assunto;
    }

    public String obterRemetente () {
        return remetente;
    }

    public void adicionarDestinatario (String destinatario) {
        destinatarios.add(destinatario);
    }

    public Boolean enviar () {
        Email email = new Email(
            assunto,
            corpo.montar(),
            destinatarios,
            remetente,
            corpo.obterIdDaConta()
        );

        return email.enviar();
    }

    public class Corpo {    
        private Account conta;
        private List<Boleto> boletos;
    
        private String modeloPai;
        private String modeloItem;
    
        public Corpo (Account conta, List<Boleto> boletos) {
            this.conta = conta;
            this.boletos = boletos;
        }
    
        public void definirModeloPai (String modeloPai) {
            this.modeloPai = modeloPai;
        }
    
        public void definirModeloItem (String modeloItem) {
            this.modeloItem = modeloItem;
        }
    
        public Id obterIdDaConta () {
            return conta.Id;
        }
        
        private String obterPrimeiroNomeDaConta () {
            return ContaUtils.obterPrimeiroNomeDaConta(conta);
        }
    
        private String montarItem (Boleto item) {
            return String.format(modeloItem, new List<String> {
                item.url,
                formatarValor(item.valor),
                formatarDataDeVencimento(item.dataDeVencimento)
            });
        }
    
        private String montarLista () {
            List<String> itens = new List<String>();
    
            for (Boleto item : boletos) {
                itens.add(montarItem(item));
            }
    
            return String.join(itens, '<br />');
        }
    
        public String montar () {
            return String.format(modeloPai, new List<String> {
                obterPrimeiroNomeDaConta(),
                montarLista()
            });
        }

        private String formatarValor (String valor) {
            String reais = valor.substringBefore('.').leftPad(1, '0');
            String centavos = valor.substringAfter('.').rightPad(2, '0');

            return 'R$ ' + reais + ',' + centavos;
        }

        private String formatarDataDeVencimento (Datetime data) {
            return data.format(FORMATO_DA_DATA_DE_VENCIMENTO);
        }
    }

    public class Boleto {
        public String url;
        public String valor;
        public Datetime dataDeVencimento;
    }
}