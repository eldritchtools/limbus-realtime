defmodule LimbusRealtime.Realtime.Components.Chat.Effects do
  alias Phoenix.Channel

  def execute(effects, socket, room_state, component_state) when is_list(effects) do
    Enum.each(effects, &execute(&1, socket, room_state, component_state))
  end

  def execute({:broadcast_message, message}, socket, _room_state, _component_state) do
    # message = %{message | user: socket.assigns.user}
    Channel.broadcast!(socket, "message", message)
  end

  def execute({:send_history, history}, socket, _room_state, component_state) do
    online_list =
      Enum.reduce(component_state.participants, [], fn
        {_, participant}, ids ->
          [get_id(participant) | ids]
      end)

    Channel.push(socket, "history", %{
      history: history,
      online_list: online_list,
      user_count: map_size(component_state.participants)
    })
  end

  def execute({:broadcast_presence, type, data}, socket, _room_state, component_state) do
    case type do
      :joined ->
        Channel.broadcast!(socket, "presence", %{
          type: :joined,
          id: get_id(data),
          user_count: map_size(component_state.participants)
        })

      :left ->
        Channel.broadcast!(socket, "presence", %{
          type: :left,
          id: get_id(data),
          user_count: map_size(component_state.participants)
        })
    end
  end

  defp get_id(%{id: id, is_hidden: is_hidden}) do
    if is_hidden do
      id |> String.split(":", parts: 2) |> List.first()
    else
      id
    end
  end
end
