module PrivacyAnalytics
  class ProcessExportRequestJob < ApplicationJob
    queue_as :default

    def perform(export_request_id)
      ExportSubjectData.call(export_request_id)
    end
  end
end
