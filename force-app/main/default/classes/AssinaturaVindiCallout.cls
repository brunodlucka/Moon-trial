/**
 * @Author: Bruno Pereira
 * @Descrição: Integração com apis de assinatura da Vindi
 * @Data: 29/09/2021 
 */

 public class AssinaturaVindiCallout extends BaseCallOut {
  Log log;
  String comments;

  public AssinaturaVindiCallout() {
      this.log = new Log();
  }
  
  public AssinaturaVindiCallout(Log log) {
    this.log = log;
  }

  public AssinaturaVindiCallout(Log log, String comments) {
    this.log = log;
    this.comments = comments;
  }

  public SubscriptionResponse cadastrar(SBQQ__Quote__c quote, Account conta) {

    if(conta.Id_Assinatura_Vindi__c != null){
      SubscriptionResponse assinaturaExistente = obterAssinatura(conta.Id_Assinatura_Vindi__c);
      if(assinaturaExistente.subscription.status == 'active'){
        throw new GenericException('Assinatura duplicada!');
      }
    }

    Subscription assinatura = new Subscription();
    assinatura.converterDa(quote, conta);

    HttpRestBuilder builder = new HttpRestBuilder();
      response = builder
      .setCustomSettings('CriarAssinaturaVindi')
      .setBody((JSON.serialize(assinatura)))
      .send();

      SubscriptionResponse assinaturaResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
      assinaturaResponse.limiteRequisicoesAtingido = limiteRequisicoesAtingido();
      this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
      return assinaturaResponse;
  }

  public SubscriptionResponse atualizarDataVencimento(SubscriptionUpdateDueDay sub, String assinaturaId) {

    HttpRestBuilder builder = new HttpRestBuilder();
    response = builder
      .setCustomSettings('AtualizaAssinaturaVindi')
      .addPath(assinaturaId)
      .setBody((JSON.serialize(sub)))
      .send();

      SubscriptionResponse subscriptionResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
      this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
      return subscriptionResponse;
  }

  // utilizado para atualizar a assinatura vinculando um cartão de crédito
  public SubscriptionResponse atualizar(PaymentProfile IdPerfilPagamento, String assinaturaId) {

    PaymentProfile payment = new PaymentProfile();
    payment.id = IdPerfilPagamento.id;
    Subscription assinatura = new Subscription();
    assinatura.payment_profile = payment;
    assinatura.payment_method_code = VindiUtils.CARTAO_CREDITO_CODE;

    HttpRestBuilder builder = new HttpRestBuilder();
    response = builder
      .setCustomSettings('AtualizaAssinaturaVindi')
      .addPath(assinaturaId)
      .setBody((JSON.serialize(assinatura)))
      .send();

      SubscriptionResponse subscriptionResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
      this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
      return subscriptionResponse;
  }

  // utilizado para atualizar a assinatura vinculando uma conta bancária
  public SubscriptionResponse atualizar(PaymentProfile IdPerfilPagamento, String assinaturaId, String banco) {

    PaymentProfile payment = new PaymentProfile();
    payment.id = IdPerfilPagamento.id;
    Subscription assinatura = new Subscription();
    assinatura.payment_profile = payment;
    assinatura.payment_method_code = String.isNotEmpty(banco) ? VindiUtils.obterPaymentMethodsCodeDo(banco) : null;

    HttpRestBuilder builder = new HttpRestBuilder();
    response = builder
      .setCustomSettings('AtualizaAssinaturaVindi')
      .addPath(assinaturaId)
      .setBody((JSON.serialize(assinatura)))
      .send();

      SubscriptionResponse subscriptionResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
      this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
      return subscriptionResponse;
  }  

  public SubscriptionResponse obterAssinatura(String assinaturaId) {
    HttpRestBuilder builder = new HttpRestBuilder();
    response = builder
      .setCustomSettings('ConsultaAssinaturaVindi')
      .addPath(assinaturaId)
      .send(); 
      this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

      SubscriptionResponse subscriptionResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));

      return subscriptionResponse;
  }

  public ProductItemResponse obterProductItems(String assinaturaId) {
    HttpRestBuilder builder = new HttpRestBuilder();

    String quantidadeDeRegistros = '50';
    Map<String, String> paramsUrl = new Map<String, String>();
    paramsUrl.put('per_page', quantidadeDeRegistros);

    response = builder
        .setCustomSettings('ConsultaProductItemAssinaturaVindi')
        .mergeEndpointField('{id}', assinaturaId)
        .setParams(paramsUrl)
        .send();    

    if (erroServico()){
        throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
    }    

    this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

    ProductItemResponse productItemResponse = ((ProductItemResponse) JSON.deserialize(response.getBody(), ProductItemResponse.class));

    // incluindo pesquisa paginada na API
    Decimal totalRegistros = response.getHeader('Total') != null ? Decimal.valueOf(response.getHeader('Total')) : 0;
    Decimal totalPorPagina = response.getHeader('Per-Page') != null ? Decimal.valueOf(response.getHeader('Per-Page')) : 0;

    if (totalRegistros > totalPorPagina) {
        Decimal qtdPaginas = Math.ceil(totalRegistros / totalPorPagina);

        // começa na pagina 2, pois a pagina 1 já foi requisitada
        for (Integer pagina = 2; pagina <= qtdPaginas; pagina++) {

            paramsUrl.put('page', String.valueOf(pagina));
            
            HttpRestBuilder builderUrlAddPage = new HttpRestBuilder();
            response = builderUrlAddPage
            .setCustomSettings('ConsultaProductItemAssinaturaVindi')
            .mergeEndpointField('{id}', assinaturaId)
            .setParams(paramsUrl)
            .send();

            if (erroServico()) {
                throw new CallOutVindiException('endpoint: ' + builder.getHttpRequest().getendpoint() + '  -  Response body:' + response.getBody());
            }

            this.log.add(builderUrlAddPage.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

            ProductItemResponse productItemResponsePaginado = (ProductItemResponse) JSON.deserialize(response.getBody(), ProductItemResponse.class);

            if (productItemResponsePaginado != null && !productItemResponsePaginado.product_items.isEmpty()) {
                productItemResponse.product_items.addAll(productItemResponsePaginado.product_items);
            }
        }
    }    

    return productItemResponse;
  }

  public SubscriptionResponse obterAssinaturaPorCustomer(String customerId) {
    SubscriptionResponse subscriptionResponse = new SubscriptionResponse();
    Map<String, String> paramsUrlMap = new Map<String, String>();
    paramsUrlMap.put('query', 'status%3Dactive%20customer_id%3D' + customerId);
    paramsUrlMap.put('sort_by', 'created_at');
    paramsUrlMap.put('sort_order', 'desc');
    HttpRestBuilder builder = new HttpRestBuilder();
    response = builder
      .setCustomSettings('ConsultaAssinaturaVindi')
      .setParams(paramsUrlMap)
      .send(); 
    this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
    subscriptionResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
    return subscriptionResponse;
  }

  public SubscriptionResponse deletarAssinatura(String assinaturaId){
    String path = assinaturaId + '?cancel_bills=true';
    if (!String.isEmpty(this.comments)) { path += '&comments=' + this.comments; }

    HttpRestBuilder builder = new HttpRestBuilder();
    response = builder
      .setCustomSettings('DeletaAssinaturaVindi')
      .addPath(path)
      .send();
    SubscriptionResponse subscriptionResponse = ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));

    this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
    return subscriptionResponse;
  }

  public void salvarLogs(SBQQ__Quote__c quote) {
    if(quote != null) {
      this.log.setCotacao(quote.Id);
    }
    this.log.salvar();
  }

  
  public void salvarLogs() {
      this.log.salvar();
  }

  public SubscriptionResponse gerarPeriodoNaAssinatura(String idDaAssinaturaVindi) {
    HttpRestBuilder builder = new HttpRestBuilder();

    HttpResponse response = builder
        .setCustomSettings('GerarPeriodoNaAssinaturaVindi')
        .mergeEndpointField('{id}', String.valueOf(idDaAssinaturaVindi))
        .send();

    this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

    if (response.getStatusCode() != StatusCode.CREATED) {
        return null;
    }

    return ((SubscriptionResponse)JSON.deserialize(response.getBody(), SubscriptionResponse.class));
  }

  

  public class SubscriptionResponse {
      public Subscription subscription { get; set; }
      public List <Subscription> subscriptions { get; set; }
      public Period period { get; set; }
      public List<Error> errors { get; set; }
      public Bill bill { get; set; }
      public Boolean limiteRequisicoesAtingido { get; set; }

      public String obterIdDoPeriodo () {
          return period.obterId();
      }

      public Boolean criouAssinaturaComSucesso () {
          return subscription != null;
      }

      public Boolean falhaNaChamada() {return errors?.size() > 0;}      
  }

  public virtual class Subscription {
    public PaymentProfile payment_profile { get; set; }
    public String start_at { get; set; }
    public String next_billing_at { get; set; }
    public Integer plan_id { get; set; }
    public Integer id { get; set; }
    public String customer_id { get; set; }
    public String code { get; set; }
    public String payment_method_code { get; set; }
    public List<ProductItem> product_items { get; set; }
    public String status { get; set; }

    public Date obterDataVencimentoFormatada() { 
      return String.isNotEmpty(this.next_billing_at) ? Date.valueOf(this.next_billing_at): null;
    }

    public Date obterDataVencimentoFormatada() { 
      return String.isNotEmpty(this.next_billing_at) ? Date.valueOf(this.next_billing_at): null;
    }

    public void converterDa (SBQQ__Quote__c quote, Account conta) {
      PaymentProfile payment_profile = new PaymentProfile();
      if((quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.CARTAO_CREDITO && 
          quote.Recorrencia__c == OpportunityPickListsValues.ANUAL_CARTAO_CREDITO) || quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.PIX) {
        payment_profile = null;
      }else {
        payment_profile.id = quote.SBQQ__Opportunity2__r.IdVindiPerfilPagamento__c;
      }

      this.payment_profile = payment_profile;
      this.plan_id = ConfiguracaoEmpresaUtils.obterPlanIdVindi();

      Date dataDeVencimento;

      if (quote.SBQQ__Opportunity2__r.Data_de_Vencimento__c != null) {
        dataDeVencimento = Date.valueOf(quote.SBQQ__Opportunity2__r.Data_de_Vencimento__c);
      }

      if(quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.CARTAO_CREDITO) {
        if (quote.Recorrencia__c == OpportunityPickListsValues.ANUAL_CARTAO_CREDITO) { this.payment_method_code = VindiUtils.CASH_CODE; }
        else { this.payment_method_code = VindiUtils.CARTAO_CREDITO_CODE; }

        if (dataDeVencimento != null && dataDeVencimento == System.today()) {
          this.start_at = '';
        } else {
          this.start_at = obterDataVencimento(quote);
        }
        
      }else if(quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.DEBITO_CONTA) {
        this.payment_method_code = VindiUtils.obterPaymentMethodsCodeDo(quote.SBQQ__Opportunity2__r.Banco__c);
        this.start_at = obterDataVencimento(quote);
      } else if (quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.PIX) {
        this.payment_method_code = VindiUtils.PIX_CODE;
      } else if (quote.SBQQ__Opportunity2__r.Forma_de_Pagamento__c == OpportunityPickListsValues.BB_REALIZA) {
        this.payment_method_code = VindiUtils.CASH_CODE;
      } else {
        this.payment_method_code = VindiUtils.BOLETO_CODE;
        
        if (dataDeVencimento != null && dataDeVencimento == System.today()) {
          this.start_at = '';
        } else {
          this.start_at = obterDataVencimento(quote);
        }
      }

      this.customer_id = conta.id_Vindi__c;

      List<SBQQ__QuoteLine__c> quoteLines = new QuoteLineRepository().obterPorCotacao(new List<String>{quote.Id});
      this.product_items = new List<ProductItem>();

      for(SBQQ__QuoteLine__c quoteLine: quoteLines) {
            ProductItem produto = new ProductItem();
            PricingSchema preco = new PricingSchema();
            Discount desconto = new Discount();
            List<Discount> listaDeDescontos = new List<Discount>();

            verificarTermoDaAssinaturaPadrao(quoteLine);
            produto.cycles = quoteLine.SBQQ__Quote__r.Recorrencia__c.contains('Anual') ? 1 : 12;
            produto.quantity = (Integer)quoteLine.SBQQ__Quantity__c;
            produto.product_id = Integer.valueOf(quoteLine.SBQQ__Product__r.IdVindi__c);

            //Campos do Pricing Schema:
            preco.price = calcularPrecoDoProduto(quoteLine, produto.cycles);
            preco.schema_type = 'per_unit'; 
            produto.pricing_schema = preco;

            //Campos do desconto:
            if(quoteLine.SBQQ__TotalDiscountAmount__c !=null) {
              desconto.amount = calcularDesconto(quoteLine);
              desconto.cycles = quoteLine.SBQQ__Quote__r.Recorrencia__c.contains('Anual') ? 1 : 12;
              desconto.discount_type ='amount';
              listaDeDescontos.add(desconto);

              if(desconto.amount > 0)
                produto.discounts = listaDeDescontos;
            }

            this.product_items.add(produto);
      }
    }
     
    private String obterDataVencimento(SBQQ__Quote__c quote) {
      String dataVencimentoString = quote.SBQQ__Opportunity2__r.Data_de_Vencimento__c;
      Date dataVencimento = Date.valueOf(dataVencimentoString);
      if(dataVencimento <= Date.today()) {
        return String.valueOf(dataVencimento.addMonths(1));
      }
      return dataVencimentoString;
    }

    public void verificarTermoDaAssinaturaPadrao(SBQQ__QuoteLine__c quoteLine) {
      if(quoteLine.SBQQ__DefaultSubscriptionTerm__c == null) {
        quoteLine.SBQQ__DefaultSubscriptionTerm__c = 1;
      }
    }

    public Decimal calcularPrecoDoProduto(SBQQ__QuoteLine__c quoteLine, Integer ciclos) {
      Decimal calcularPreco = (Decimal) (quoteLine.SBQQ__ListPrice__c / ciclos);
      return calcularPreco.setScale(2, RoundingMode.DOWN);
    }

    public Decimal calcularDesconto(SBQQ__QuoteLine__c quoteLine) {
      Integer ciclos = quoteLine.SBQQ__Quote__r.Recorrencia__c.contains('Anual') ? 1 : 12;
      Decimal calcularDesconto = (Decimal) quoteLine.SBQQ__TotalDiscountAmount__c / ciclos;
      return calcularDesconto.setScale(4);
    }

    public ProductItem obterProduto(String productId) {
      if(product_items == null) { return null;}

      for(ProductItem pi : product_items) {
        if(pi.product.id == productId) {
          return pi;
        }
      }
      return null;
    }  
  }

  public class Discount {
    public String discount_type { get; set; }
    public Decimal amount { get; set; }
    public Decimal percentage { get; set; }
    public Integer cycles { get; set; }
    public String id {get; set; }

    public Boolean porValor() {
      return amount != null && amount > 0;
    }

    public Boolean porPercentual() {
      return percentage != null && percentage > 0;
    }

    public Decimal calcularValorDoPercentual(Decimal valorPlano) {
      return valorPlano * (percentage/100);
    } 
  }

  public class PricingSchema {
    public Decimal price { get; set; }
    public String schema_type { get; set; }
  }

  public class ProductItemResponse {
    public List<ProductItem> product_items { get; set; }

    public ProductItem obterProductItem(String productItemId) {
        if (product_items == null) { return null; }

        for (ProductItem pi : product_items) {
            if (pi.id == Integer.valueOf(productItemId)) {
                return pi;
            }
        }
        return null;    
    }   
  }

  public class ProductItem {
    public Integer id { get; set; }
    public Integer uses { get; set; }
    public String status { get; set; }
    public Integer cycles { get; set; }
    public Product product {get; set; }
    public Integer quantity { get; set; }
    public Integer product_id { get; set; }
    public Integer subscription_id { get; set; }
    public List<Discount> discounts { get; set; }
    public PricingSchema pricing_schema { get; set; }

    public Decimal calcularDescontoTotalAssinatura(){
        Decimal descontoTotal = 0;

        for(Discount desconto : discounts) {
          Decimal valor = 0;

          if(desconto.porValor()) {
            valor = desconto.amount * (Decimal) desconto.cycles;
          }else if(desconto.porPercentual()) {
            valor = desconto.calcularValorDoPercentual(valorPlano()) * (Decimal) desconto.cycles;
          }

          descontoTotal += valor;
        }
        return descontoTotal;
    }
      
    public Decimal calcularDescontoMensalAssinatura() {
        Decimal descontoTotal = 0;

        for(Discount desconto : discounts) {
          Decimal valor = 0;

          if(desconto.porValor()) {
            valor = desconto.amount;
          }else if(desconto.porPercentual()) {
            valor = desconto.calcularValorDoPercentual(valorPlano());
          }

          descontoTotal += valor;
        }

        return descontoTotal;
     }

    public Decimal valorPlano() {
      return pricing_schema.price * quantity;
    }

    public Decimal valorLiquido() {return (valorPlano() - calcularDescontoMensalAssinatura()).setScale(2);}
  }

  public class Product {
    public String id { get; set; }
    public String name { get; set; }
  }

  public class PaymentProfile {
      public String id { get; set; }

      public PaymentProfile converterDa (String IdPerfilPagamento) {
        PaymentProfile payment = new PaymentProfile();
        payment.id = IdPerfilPagamento;
        return payment;
      }
  }

  public class SubscriptionUpdateDueDay extends Subscription {
    public String billing_trigger_type { get; set; }
    public String billing_trigger_day { get; set; }
  }

    public class Period {
        public Integer id { get; set; }

        public String obterId () {
            return String.valueOf(id);
        }
    }

    public class Bill {
        public List<Charge> charges { get; set; }
    }

    public class Charge {
        public Integer id { get; set; }
    }
}