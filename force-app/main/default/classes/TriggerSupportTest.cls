/**
 * @Author: Bruno Pereira
 * @Descrição: Teste TriggerSupport.
 * @Data: 24/02/2022
 * 
 */
@isTest
public class TriggerSupportTest {
  @TestSetup
  static void criarDados () {
      TriggerFlow__c tf = new TriggerFlow__c();

      tf.Oportunidade_Trigger__c = true;
      tf.Conta_Trigger__c = true;
      tf.Contrato_Pai_Trigger__c = true;
      tf.SBQQ_Quote_Trigger__c = true;
      tf.Contrato_Trigger__c = true;
      tf.SBQQ_Subscription_Trigger__c = true;
      tf.Resgate_Trigger__c = true;
      tf.Caso_Trigger__c = true;
      tf.Resgate_Trigger__c = true;
      tf.Resgate_de_Credito_Trigger__c = true;
      tf.Carta_de_Credito_Trigger__c = true;
      tf.Sinonimo_Trigger__c = true;
      tf.Administracao_Hotelaria_Trigger__c = true;

      insert tf;
  }

  @isTest
  static void oportunidadeTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.oportunidadeTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void contaTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.contaTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void contratoPaiTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.contratoPaiTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void SBQQQuoteTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.SBQQQuoteTriggerAtivada();
      System.assertEquals(true, teste);
  }
  
  @isTest
  static void contratoTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.contratoTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void SBQQSubscriptionTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.SBQQSubscriptionTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void resgateTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.resgateTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void casoTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.casoTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void resgateDeCreditoTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.resgateDeCreditoTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void cartaDeCreditoTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.cartaDeCreditoTriggerAtivada();
      System.assertEquals(true, teste);
  }

  @isTest
  static void administracaoHotelariaTriggerAtivada_Test() {
      System.assertEquals(true, TriggerSupport.administracaoHotelariaTriggerAtivada());
  }

  //-----------------------------------------------------//
  @isTest
  static void oportunidadeTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Oportunidade_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.oportunidadeTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void contaTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Conta_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.contaTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void contratoPaiTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Contrato_Pai_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.contratoPaiTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void SBQQQuoteTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.SBQQ_Quote_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.SBQQQuoteTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void contratoTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Contrato_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.contratoTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void SBQQSubscriptionTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.SBQQ_Subscription_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.SBQQSubscriptionTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void resgateTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Resgate_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.resgateTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void casoTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Caso_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.casoTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void resgateDeCreditoTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Resgate_de_Credito_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.resgateDeCreditoTriggerAtivada();
    System.assertEquals(false, teste);
  }

  @isTest
  static void cartaDeCreditoTriggerAtivada_Desativado_Test() {
    TriggerFlow__c tf = selecionarTriggerFlowExistente();
    tf.Carta_de_Credito_Trigger__c = false;
    update tf;
    Boolean teste = TriggerSupport.cartaDeCreditoTriggerAtivada();
    System.assertEquals(false, teste);
  }
    
  public static TriggerFlow__c selecionarTriggerFlowExistente() {
        return [SELECT ID,
                Oportunidade_Trigger__c,
                Conta_Trigger__c,
                Contrato_Pai_Trigger__c,
                SBQQ_Quote_Trigger__c,
                Contrato_Trigger__c,
                SBQQ_Subscription_Trigger__c,
                Resgate_Trigger__c,
                Caso_Trigger__c,
                Resgate_de_Credito_Trigger__c,
                Carta_de_Credito_Trigger__c
                FROM TriggerFlow__c
                LIMIT 1];
    }
    
  @isTest
  static void disableTriggerTest() {
      Test.startTest();
      TriggerSupport.disableTrigger();
      Test.stopTest();
      
      System.assertEquals(false,TriggerSupport.enabledTriggerRuntime);
  }
    
  @isTest
  static void enabledTriggerTest() {
      TriggerSupport.disableTrigger();
      
      Test.startTest();
      TriggerSupport.enableTrigger();
      Test.stopTest();
      
      System.assertEquals(true,TriggerSupport.enabledTriggerRuntime);
  }
    
  @isTest
  static void sinonimoTriggerAtivada_Test() {
      Boolean teste = TriggerSupport.sinonimoTriggerAtivada();
      System.assertEquals(true, teste);
  }

}