({
    onAgentTransferConversation: function(cmp, message, helper) {
        if (message && message.getParam('workItemId')) {
            var omniAPI = cmp.find("omniToolkit");
            var workItemId = message.getParam('workItemId');
    
            omniAPI.getAgentWorks().then(function(result) {
                var works = JSON.parse(result.works);
    
                works.forEach(work => {
                    if (workItemId.includes(work.workItemId)) {
                        omniAPI.closeAgentWork({ workId: work.workId });
                    }
                });
            });
        }          
    }
})