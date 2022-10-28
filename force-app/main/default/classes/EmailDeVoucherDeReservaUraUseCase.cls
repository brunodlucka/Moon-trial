public class EmailDeVoucherDeReservaUraUseCase {

    String idDaConta;
    String idDoProtocolo;

    AccountRepository accountRepo;
    ProtocoloRepository protocoloRepo;
    ResgateRepository resgateRepo;
    CaseRepository caseRepo;
    ContactRepository contactRepo;
    AdministracaodeAssuntosRepository assuntoRepo;
    CaseFactory caseFactory;
    Log log;

    public EmailDeVoucherDeReservaUraUseCase(String idDaConta, String idDoProtocolo) {
        this.idDaConta = idDaConta;
        this.idDoProtocolo = idDoProtocolo;

        this.accountRepo = new AccountRepository();
        this.protocoloRepo = new ProtocoloRepository();
        this.resgateRepo = new ResgateRepository();
        this.caseRepo = new CaseRepository();
        this.contactRepo = new ContactRepository();
        this.assuntoRepo = new AdministracaodeAssuntosRepository();
        this.caseFactory = new CaseFactory();
        this.log = new Log();
    }

    public Retorno executar() {
        Account conta = this.accountRepo.obterPorId(this.idDaConta);
        if (conta == null) {
            throw new ContaNaoEncontradaException('A conta `' + this.idDaConta + '` não foi encontrada.');
        }
        if (conta.Email__c == null) {
            throw new ContaSemEmailException('O e-mail da conta está nulo.');
        }

        Contact contato = this.contactRepo.obterContatoPrincipalDa(conta);
        if(contato == null) {
            throw new ContatoNaoEncontradoException('Não foi possível encontrar o contato principal da conta: `' + this.idDaConta + '`.');
        }

        Protocolo__c protocolo = this.protocoloRepo.obterPorId(this.idDoProtocolo);
        if(protocolo == null) {
            throw new ProtocoloNaoEncontradoException('O protocolo `' + this.idDoProtocolo + '` não foi encontrado.'); 
        }

        List<Resgate__c> resgates = this.resgateRepo.obterUltimasReservasDaConta(this.idDaConta, new List<String>{ResgatePickListsValues.CONFIRMADO}, 10);
        // limitado a 10 registros devido ao método sendEmail() na classe Email,
        // que só pode ser chamado até 10 vezes em uma mesma transação

        if(resgates.isEmpty()) {
            throw new ResgateNaoEncontradoException('Nenhum resgate foi encontrado para a conta informada.');
        }

        Retorno retorno = enviarVouchers(resgates);

        if(!retorno.vouchersEnviados.isEmpty()) {
            executarProcessosSalesforce(conta, contato);
        }

        return retorno;
    }

    private Retorno enviarVouchers(List<Resgate__c> resgates) {

        Retorno retorno = new Retorno();

        for(Resgate__c resgate : resgates) {
            ResgateWrapper resgateEncapsulado = new ResgateWrapper(resgate);

            Boolean enviadoComSucesso;
            Exception excecao;
            try {
                enviadoComSucesso = new EmailDeVoucherDeReserva(resgateEncapsulado).enviar();
            } catch (Exception ex) {
                enviadoComSucesso = false;
                excecao = ex;
            }

            if(enviadoComSucesso) {
                retorno.vouchersEnviados.add(resgateEncapsulado.obterIdDoResgate());
            }
            else {
                retorno.falha.add(resgateEncapsulado.obterIdDoResgate());
                this.log.voucherNaoEnviado(resgateEncapsulado, excecao);
            }
        }

        if(retorno.falha.isEmpty()) {
            retorno.sucesso = true;
            retorno.mensagem = preencherMensagemDeSucesso(retorno.vouchersEnviados);
        }
        else {
            retorno.sucesso = false;
            retorno.mensagem = preencherMensagemDeFalha(retorno.falha);
            this.log.salvar();
        }

        return retorno;
    }

    private String preencherMensagemDeSucesso(List<String> vouchers) {
        return
        apenasUmVoucher(vouchers)
        ?
        'Voucher enviado com sucesso!'
        :
        'Vouchers enviados com sucesso!';
    }

    private Boolean apenasUmVoucher(List<String> vouchers) {return vouchers.size() == 1;}

    private String preencherMensagemDeFalha(List<String> vouchers) {
        return
        apenasUmVoucher(vouchers)
        ?
        'Ocorreu um erro no envio do voucher, verifique na lista de falha.'
        :
        'Ocorreu um erro no envio de ' + vouchers.size() + ' vouchers, verifique na lista de falha.';
    }

    private void executarProcessosSalesforce(Account conta, Contact contato) {
        Savepoint sp = Database.setSavepoint();
        try {
            criarCaso(conta, contato);
        } catch (DmlException e) {
            Database.rollback(sp);
            throw e;
        }
    }


    private void criarCaso(Account conta, Contact contato) {
        Administracao_de_Assuntos__c assunto = this.assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.EMISSAO_DE_VOUCHER);

        if (assunto == null) {
            throw new AssuntoNaoEncontradoException('Não foi possível encontrar o assunto de emissão de voucher.');
        }

        Case caso = this.caseFactory.criarCasoDeAtendimento(conta.Id, this.idDoProtocolo, assunto.Id);
        caso.ContactId = contato.Id;

        try {
            this.caseRepo.cadastrar(caso);
        } catch (DmlException e) {
            throw new CasoNaoInseridoException('Não foi possível inserir o caso de emissão de boleto.', e);
        }
    }

    public class Retorno {
        public Boolean sucesso;
        public String mensagem;
        public List<String> vouchersEnviados;
        public List<String> falha;

        public Retorno() {
            this.vouchersEnviados = new List<String>();
            this.falha = new List<String>();
        }
    }

    public class ContaNaoEncontradaException extends Exception {}

    public class ResgateNaoEncontradoException extends Exception {}

    public class ProtocoloNaoEncontradoException extends Exception {}

    @TestVisible
    private class ContatoNaoEncontradoException extends Exception {}

    @TestVisible
    private class ContaSemEmailException extends Exception {}

    @TestVisible
    private class AssuntoNaoEncontradoException extends Exception {}

    private class CasoNaoInseridoException extends Exception {}
}