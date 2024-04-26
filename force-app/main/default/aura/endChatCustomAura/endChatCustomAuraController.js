({
    onAgentTransferConversation: function(cmp, message, helper) {
        if (message && message.getParam('workItemId')) {
            var omniAPI = cmp.find("omniToolkit");
            var workItemId = message.getParam('workItemId');
    
            console.log('workItemId AURA: ' + workItemId);
    
            omniAPI.getAgentWorks().then(function(result) {
                var works = JSON.parse(result.works);
                console.log('ENTROU NO GETWORKS....');
                console.log(works);
    
                works.forEach(work => {
                    console.log('ENTROU NO LOOP DO WORKS.....');
                    console.log(work);
    
                    if (workItemId.includes(work.workItemId)) {
                        console.log('ENCONTROU o agentWorkId...');
    
                        omniAPI.closeAgentWork({ workId: work.workId }).then(function(res) {
                            console.log('ENTROU no closeAgentWork...');
                            console.log(work.workId);
            
                            if (res) {
                                console.log("Trabalho encerrado com sucesso!");
                                var mc = cmp.find("FecharJanelaChatMessageChannel");
                                var payload = { closeTab: 'true' };
                                mc.publish(payload);
                            } else {
                                console.log("Houve um erro para encerrar o trabalho do agente.");
                            }
                        }).catch(function(error) {
                            console.log("Houve um erro para encerrar o trabalho do agente.");
                            console.log(error);
                        });
                    }
                });
            });
        }          
    }
})