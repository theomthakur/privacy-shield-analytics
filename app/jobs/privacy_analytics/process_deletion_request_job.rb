module PrivacyAnalytics
  class ProcessDeletionRequestJob < ApplicationJob
    queue_as :default

    def perform(deletion_request_id)
      DeleteSubjectData.call(deletion_request_id)
    end
  end
end
