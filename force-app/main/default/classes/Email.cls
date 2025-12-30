public class Email {
    private String assunto;
    private String corpo;
    private List<String> destinatarios;
    public String remetente;
    public String recordId;
    List<Messaging.EmailFileAttachment> anexos;
    private Boolean enviadoComSucesso = true;

    public Email(String assunto, String corpo, List<String> destinatarios, String remetente, String recordId) {
        this.assunto = assunto;
        this.corpo = corpo;
        this.destinatarios = destinatarios;
        this.remetente = remetente;
        this.recordId = recordId; // necessário para salvar registro de atividade relacionado
        this.anexos = new List<Messaging.EmailFileAttachment>();
    }

    public Email() {}

    public void montarAnexo(Blob corpo, String nomeArquivo, String tipoConteudo, Boolean setInline) {
        Messaging.EmailFileAttachment anexo = new Messaging.EmailFileAttachment();
        anexo.setBody(corpo);
        anexo.setFileName(nomeArquivo);
        anexo.setContentType(tipoConteudo);
        anexo.setInline(setInline);

        this.anexos.add(anexo);
    }

    public Boolean enviar() {
        try{
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setSubject(assunto);
            email.setToAddresses(destinatarios);
            email.setWhatId(recordId);
            email.setSaveAsActivity(true);
            email.setTreatBodiesAsTemplate(true);

            String[] remetentes = new String[]{remetente};
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address =: remetentes];

            if (owea.size() > 0) {
                email.setOrgWideEmailAddressId(owea.get(0).Id);
            }
            email.setHtmlBody(corpo);

            if(!anexos.isEmpty()) {
                email.setFileAttachments(anexos);
            }

            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});

            return enviadoComSucesso;

        } catch(Exception ex){
            new Log().excecao(ex);
            return false;
        }
    }

    public Boolean enviarEmailsEmMassa(List<Resgate__c> resgates,Id emailTemplateId,Id orgwideEmailAddressId,Map<String, Contact> contaContatoMap) {

        try {

            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

            for (Resgate__c resgate : resgates) {
                
                Id contactId = contaContatoMap.get(resgate.Conta__c).Id;

                if (contactId == null) continue;

                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

                email.setTemplateId(emailTemplateId);

                email.setTargetObjectId(contactId);

                email.setOrgWideEmailAddressId(orgwideEmailAddressId);

                email.setWhatId(resgate.Id);

                email.setSaveAsActivity(true);

                emails.add(email);

                resgate.EmailCancelamentoGratisEnviado__c = true;
            }

            Messaging.SendEmailResult[] results = Messaging.sendEmail(emails, false);
            
        } catch (Exception ex) {
            new Log().excecao(ex);
            return false; 
        }

        return enviadoComSucesso; 
    }
}