public class PeriodoVindiCallout extends BaseCallOut {
   
    Log log;
   
    public PeriodoVindiCallout(Log log) {
        this.log = log;
    }

    public Integer obterCicloPeloIdAssinatura(String idAssinatura, String sort_order){
        List<String> valoresPermitidos = new List<String>{'asc','desc'};
        if(!valoresPermitidos.contains(sort_order))
            sort_order='desc';

        try {
<<<<<<< HEAD
            Map<String, String> mapParams = new Map<String, String> {
                'query' => 'subscription_id=' + idAssinatura,
=======
            
            String query = 'subscription_id:' + idAssinatura + ' AND billing_at<=' + String.valueOf(System.today());

            Map<String, String> mapParams = new Map<String, String> {
                'query' => EncodingUtil.urlEncode(query, 'UTF-8'),
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
                'sort_by' => 'cycle',
                'sort_order' => sort_order,
                'per_page' => '1'
            };
            
            HttpRestBuilder builder = new HttpRestBuilder();
            response = builder
            .setCustomSettings('ConsultarPeriodosVindi')
            .setParams(mapParams)
            .send();
            
            this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

            if(sucesso()){
                
                VindiPeriodResponse periodResponse = (VindiPeriodResponse) JSON.deserialize(response.getBody(), VindiPeriodResponse.class);

                if(periodResponse?.periods != null && periodResponse?.periods.size() > 0){
                    return periodResponse.periods[0].cycle;
                }else {
                    return 0;
                }
                
            }else {
                return null;
            }

        } catch (Exception ex) {
            this.log.excecao(ex);
            return null;
        }
    }

    public Integer obterPrimeiroCicloPeloIdAssinatura(String idAssinatura){
        return obterCicloPeloIdAssinatura(idAssinatura, 'asc');
    }

    public Integer obterUltimoCicloPeloIdAssinatura(String idAssinatura){
        return obterCicloPeloIdAssinatura(idAssinatura, 'desc');
    }
    
    public List<Period> listarPeriodosPeloIdAssinatura(String idAssinatura) {

        try {
                    
            Map<String, String> mapParams = new Map<String, String> {
                'query' => 'subscription_id=' + idAssinatura,
                'sort_by' => 'cycle',
                'sort_order' => 'desc'
            };
            
            HttpRestBuilder builder = new HttpRestBuilder();
            response = builder
            .setCustomSettings('ConsultarPeriodosVindi')
            .setParams(mapParams)
            .send();
            
            if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());
            
            this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
            
            VindiPeriodResponse periodResponse = (VindiPeriodResponse) JSON.deserialize(response.getBody(), VindiPeriodResponse.class);
            
            return periodResponse?.periods;
        } catch (CallOutVindiException ex) {

            this.log.excecao(ex);
            throw ex;
        }

    }
    
    public Period atualizarPeriodo(Integer periodId, UpdatePeriodCommand updateCommand) {
        
       try {
        HttpRestBuilder builder = new HttpRestBuilder();
        response = builder
        .setCustomSettings('AtualizarPeriodoVindi')
        .setBody(JSON.serialize(updateCommand, true))
        .mergeEndpointField('{id}', JSON.serialize(periodId))
        .send();

        if(erroServico())
        throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());
        
        this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
        VindiPeriodResponse periodResponse = (VindiPeriodResponse) JSON.deserialize(response.getBody(), VindiPeriodResponse.class);

        return periodResponse?.period;
       } catch (CallOutVindiException ex) {
        this.log.excecao(ex);
        throw ex;
       }
    }

<<<<<<< HEAD
=======
    public VindiUsageResponse obterUsosPorPeriodo(Integer periodId) {

        try {

            HttpRestBuilder builder = new HttpRestBuilder();
            response = builder
            .setCustomSettings('ConsultarPeriodosVindi')
            .addPath('/' + periodId + '/usages')
            .send();

            if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());
            
            this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);
            
            VindiUsageResponse usageResponse = (VindiUsageResponse) JSON.deserialize(response.getBody(), VindiUsageResponse.class);

            return usageResponse;
            
        } catch (Exception ex) {
            this.log.excecao(ex);
            throw ex;
        }
    }

    public VindiPeriodResponse obterPeriodosFuturos(String idAssinatura, Date dataDeCorte) {

        try {

            String query = 'subscription_id:' + idAssinatura + ' AND start_at>=' + String.valueOf(dataDeCorte);

            Map<String, String> mapParams = new Map<String, String> {
                'query' =>  EncodingUtil.urlEncode(query, 'UTF-8')
            };

            HttpRestBuilder builder = new HttpRestBuilder();
            response = builder
            .setCustomSettings('ConsultarPeriodosVindi')
            .setParams(mapParams)
            .send();

            if(erroServico())
            throw new  CallOutVindiException('endpoint:' + builder.getHttpRequest().getendpoint() + '  -  Request body:' + builder.getHttpRequest().getBody() +'  -  Response body:'+ response.getBody());

            this.log.add(builder.getHttpRequest(), response, LogTipo.INTEGRACAO_VINDI);

            VindiPeriodResponse periodResponse = (VindiPeriodResponse) JSON.deserialize(response.getBody(), VindiPeriodResponse.class);

            return periodResponse;
            
        } catch (Exception ex) {
            this.log.excecao(ex);
            throw ex;
        }
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public class VindiPeriodResponse {

        public Period period { get; set;}
        public List<Period> periods { get; set;}
        public List<Error> errors { get; set; }
        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public class Period {
        public Integer id { get; set; }
        public Integer cycle { get; set; }
        public Datetime billing_at { get; set; }
        public Datetime start_at { get; set; }
        public Datetime end_at { get; set; }

        public UpdatePeriodCommand createUpdateCommand() {

            return new UpdatePeriodCommand(end_at);
            
        }

        public Boolean isCurrent() {

            Date currentToday = CustomDate.today();

            return currentToday >= start_at.date() && currentToday <= end_at.date();
        }

        public Boolean wasBilledInTheCurrentMonth() {
            Date currentToday = CustomDate.today();
            return billing_at.year() == currentToday.year() &&  billing_at.month() == currentToday.month();
        }
    }

<<<<<<< HEAD
=======
    public class VindiUsageResponse {
        public List<Usage> usages { get; set; }
        public List<Error> errors { get; set; }
        public Boolean falhaNaChamada() {return errors?.size() > 0;}
    }

    public class Usage {
        public Integer id { get; set; }
        public String created_at { get; set; }
        public ProductItem product_item { get; set; }
        public Bill bill { get; set; }        
    }

    public class ProductItem {
        public Integer id { get; set; }
    }

    public class Bill {
        public Integer id { get; set; }
    }

>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    public class UpdatePeriodCommand {
        public string end_at {get; private set;} 

        public UpdatePeriodCommand(Datetime end_at) {
            this.end_at = JSON.serialize(end_at);
        }

        public UpdatePeriodCommand changeEndAt(Datetime end_at) {
            this.end_at = JSON.serialize(end_at);
            return this;
        }
    }

}