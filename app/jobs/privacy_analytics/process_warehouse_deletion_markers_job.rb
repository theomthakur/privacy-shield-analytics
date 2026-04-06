module PrivacyAnalytics
  class ProcessWarehouseDeletionMarkersJob < ApplicationJob
    queue_as :default

    def perform(limit: 500)
      ProcessWarehouseDeletionMarkers.call(limit: limit)
    end
  end
end
