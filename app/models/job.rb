class Job < ApplicationRecord
  include AASM

  belongs_to :client
  has_many :job_executions, dependent: :destroy

  enum :priority, { low: 0, medium: 1, high: 2 }

  scope :running, -> { where(state: "running") }
  scope :queued, -> { where(state: "queued") }
  scope :running, -> { where(state: "running") }

  aasm column: :state do
    state :queued, initial: true
    state :running
    state :completed
    state :failed
    state :stalled

    event :start do
      transitions from: :queued, to: :running
    end

    event :complete do
      transitions from: :running, to: :completed
    end

    event :fail do
      transitions from: :running, to: :failed
    end

    event :stall do
      transitions from: :running, to: :stalled
    end
  end
end