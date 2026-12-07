class AgendaItemsController < ApplicationController
  before_action :set_event
  before_action :set_agenda_item, only: %i[ edit update destroy ]

  def new
    @agenda_item = @event.agenda_items.build
    render_editor
  end

  def edit
    render_editor
  end

  def create
    @agenda_item = @event.agenda_items.build(agenda_item_params)
    if @agenda_item.save
      redirect_to_agenda("Agenda item added.")
    else
      render_editor(status: :unprocessable_content)
    end
  end

  def update
    attributes = agenda_item_params
    completion_only = attributes.keys == ["completed"]
    saved = @agenda_item.update(attributes)

    if completion_only && params[:from_dashboard] == "1"
      alert = "Could not update the agenda item." unless saved
      redirect_to events_path(anchor: "agenda-heading"), alert: alert, status: :see_other
    elsif saved
      notice = "Agenda item updated." unless completion_only
      redirect_to_agenda(notice)
    else
      render_editor(status: :unprocessable_content)
    end
  end

  def destroy
    @agenda_item.destroy!
    redirect_to_agenda("Agenda item deleted.")
  end

  private
    def set_event
      @event = Event.find(params[:event_id])
    end

    def set_agenda_item
      @agenda_item = @event.agenda_items.find(params[:id])
    end

    def agenda_item_params
      params.expect(agenda_item: %i[ title starts_at completed ])
    end

    def render_editor(status: :ok)
      render "events/show", locals: { agenda_draft: @agenda_item }, status: status
    end

    def redirect_to_agenda(notice)
      redirect_to event_path(@event, anchor: "agenda-heading"), notice: notice, status: :see_other
    end
end
