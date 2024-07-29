/**
 * @Author: Bruno Pereira/John Lima
 * @Descrição: Integração com apis de cadastro/atualização de clientes na Vindi.
 * @Data: 14/09/2021
 */

public class ClienteVindiCallout extends BaseCallOut {

    Log log;

    public ClienteVindiCallout() {
        this.log = new Log();
    }

    public ClienteVindiCallout(Log log) {
        this.log = log;
    }

    public CustomerResponse consultarPorCpf(String cpf) {

        Map<String, String> parametrosUrl = new Map<String,String>();
        parametrosUrl.put('query', 'registry_code:' + cpf);
        parametrosUrl.put('sort_by', 'created_at');
        parametrosUrl.put('sort_order', 'desc');

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('ConsultaClienteVindi')
            .setParams(parametrosUrl)
            .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return (CustomerResponse) JSON.deserialize(response.getBody().replace('number', 'number_z').replace('bank_debit.caixa.operation', 'operacaoCaixa').replace('bank_debit.banco_do_brasil.reference', 'operacaoBB').replace('bank_debit.caixa_economica.reference', 'operacaoCaixaReference').replace('bank_debit.bradesco.operation', 'operacaoBradesco'), CustomerResponse.class);
    }

    public CustomerResponse cadastrar(Customer cliente) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('CriaClienteVindi')
            .setBody((JSON.serialize(cliente).replace('number_z', 'number').replace('operacaoCaixaReference', 'bank_debit.caixa_economica.reference').replace('operacaoCaixa', 'bank_debit.caixa.operation').replace('operacaoBB', 'bank_debit.banco_do_brasil.reference').replace('operacaoBradesco', 'bank_debit.bradesco.operation')))
            .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        CustomerResponse customerResponse = ((CustomerResponse)JSON.deserialize(response.getBody().replace('number', 'number_z'), CustomerResponse.class));

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return customerResponse;
    }

    public CustomerResponse atualizar(Customer cliente) {

        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('AtualizaClienteVindi')
            .addPath('/'+ String.valueOf(cliente.id))
            .setBody((JSON.serialize(cliente).replace('number_z', 'number').replace('operacaoCaixaReference', 'bank_debit.caixa_economica.reference').replace('operacaoCaixa', 'bank_debit.caixa.operation').replace('operacaoBB', 'bank_debit.banco_do_brasil.reference').replace('operacaoBradesco', 'bank_debit.bradesco.operation')))
            .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        CustomerResponse customerResponse = ((CustomerResponse)JSON.deserialize(response.getBody().replace('number', 'number_z'), CustomerResponse.class));

        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return customerResponse;
    }

    public CustomerResponse deletar(Account account) {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
            .setCustomSettings('DeletarClienteVindi')
            .addPath('/'+ String.valueOf(account.id_Vindi__c))
            .send();

        if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

        CustomerResponse customerResponse = ((CustomerResponse)JSON.deserialize(response.getBody().replace('number', 'number_z'), CustomerResponse.class));
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        return customerResponse;
    }

    public void salvarLogs() {
        this.log.salvar();
    }

    public void salvarLogs(SBQQ__Quote__c quote) {
        this.log.setCotacao(quote.Id);
        this.log.salvar();
    }

    public void salvarLogs(Account conta) {
        this.log.setConta(conta);
        this.log.salvar();
    }

    public void salvarLogs(Id contaId) {
        this.log.setContaId(contaId);
        this.log.salvar();
    }


    public class CustomerResponse {
        public Customer customer {get; set;}
        public List<Customer> customers { get; set; }
        public List<Error> errors { get; set; }

        public Boolean falhaNaChamada() {return errors?.size() > 0;}

        public Customer obterPrimeiroCliente() {
            if(customers.size() > 0) {
                return customers[0];
            }
            return null;
        }
    }

    public class Customer {
        public String id { get; set; }
        public String name { get; set; }
        public String email { get; set; }
        public String registry_code { get; set; }
        public String code { get; set; }
        public String notes { get; set; }
        public String status { get; set; }
        public String created_at { get; set; }
        public String updated_at { get; set; }
        public Metadata metadata { get; set; }
        public Address address { get; set; }
        public List<Phone> phones { get; set; }
        

        public void converterDa (Account conta) {
            this.id = conta.Id_Vindi__c; //Na criação vai ser null
            this.name = conta.Name;
            this.email = conta.Email__c;
            this.registry_code = conta.Numero_do_Documento_1__c;
            this.code = '';
            this.notes = conta.Description;
            //this.status = null; //Na criação vai ser null
            //this.created_at = String.valueOf(conta.CreatedDate);
            //this.updated_at = String.valueOf(conta.LastModifiedDate);
            
            this.metadata = new Metadata();

            Address endereco = new Address();
            endereco.street = conta.BillingStreet;
            endereco.number_z = conta.Numero_Local__c;
            endereco.additional_details = conta.Complemento__c;
            endereco.zipcode = String.valueOf(conta.BillingPostalCode);
            endereco.neighborhood = conta.Bairro__c;
            endereco.city = conta.BillingCity;
            endereco.state = conta.BillingState;
            endereco.country = 'BR';
            this.address = endereco;

            list<Phone> telefones = new List<Phone>();
                if(conta.Phone != null) {
                    Phone phone = new Phone();
                        phone.id = String.valueOf(conta.idFixo__c);
                        phone.phone_type = 'landline';
                        phone.number_z = '55'+ conta.Phone;
                        phone.extension = conta.Extensao__c;
                        telefones.add(phone);
                    }
                if(conta.Celular__c != null) {
                    Phone phone = new Phone();
                        phone.id = String.valueOf(conta.IdCelular__c);
                        phone.phone_type = 'mobile';
                        phone.number_z = '55'+ conta.Celular__c;
                        phone.extension = '';
                        telefones.add(phone);
                }
            this.phones = telefones;
        }

        public void preencherIdsDeTelefoneNa(Account conta) {
            for(ClienteVindiCallout.Phone telefone : phones ){
                if(telefone.phone_type == 'mobile'){
                    conta.idCelular__c = String.valueOf(telefone.id);
                }else if(telefone.phone_type =='landline'){
                     conta.idFixo__c = String.valueOf(telefone.id);
                }
             }
        }

        public void preencherIdClienteVindiNa(Account conta) {
            conta.Id_Vindi__c = this.id;
        }
    }

    public Class Metadata {
        public String operacaoCaixa { get; set; }
        public String operacaoBB { get; set; }
        public String operacaoCaixaReference { get; set; }
        public String operacaoBradesco { get; set; }
    }

    public class Address {
        public String street { get; set; }
        public String number_z { get; set; }
        public String additional_details { get; set; }
        public String zipcode { get; set; }
        public String neighborhood { get; set; }
        public String city { get; set; }
        public String state { get; set; }
        public String country { get; set; }
    }

    public class Phone {
        public String id { get; set; }
        public String phone_type { get; set; } 
        public String number_z { get; set; }
        public String extension { get; set; }
    }
}