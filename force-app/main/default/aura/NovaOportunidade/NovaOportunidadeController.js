({
	init : function(component, event, helper) {
		var flow = component.find("flowData");
        flow.startFlow("Oportunidade_Screen_Flow_Criacao_de_Oportunidades");
	},
  
    cancelDialog : function(component, event, helper) {
        var recId = component.get("v.recordId");
        if (!recId) {
            var homeEvt = $A.get("e.force:navigateToObjectHome");
            homeEvt.setParams({
                "scope": "Opportunity"
            });
            homeEvt.fire();
        } else {
            helper.navigateTo(component, recId);
        }
    }
    
})