defmodule DboxWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use DboxWeb, :controller
      use DboxWeb, :html

  The definitions below will be executed for every controller,
  component, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def static_paths, do: ~w(assets fonts images favicon.ico robots.txt)

  def router do
    quote do
      use Phoenix.Router, helpers: false

      # Import common connection and controller functions to use in pipelines
      import Plug.Conn
      import Phoenix.Controller
      import Phoenix.LiveView.Router
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  def controller do
    quote do
      use Phoenix.Controller, formats: [:html, :json]

      use Gettext, backend: DboxWeb.Gettext

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  def live_view do
    quote do
      use Phoenix.LiveView

      unquote(html_helpers())
    end
  end

  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(html_helpers())
    end
  end

  def html do
    quote do
      use Phoenix.Component

      # Import convenience functions from controllers
      import Phoenix.Controller,
        only: [get_csrf_token: 0, view_module: 1, view_template: 1]

      # Include general helpers for rendering HTML
      unquote(html_helpers())
    end
  end

  defp html_helpers do
    quote do
      # Translation
      use Gettext, backend: DboxWeb.Gettext

      # HTML escaping functionality
      import Phoenix.HTML
      # Core UI components
      import DboxWeb.CoreComponents

      # Common modules used in templates
      alias Phoenix.LiveView.JS
      alias DboxWeb.Layouts

      # Routes generation with the ~p sigil
      unquote(verified_routes())
    end
  end

  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: DboxWeb.Endpoint,
        router: DboxWeb.Router,
        statics: DboxWeb.static_paths()
    end
  end

  # sets up the state of live view instances (or rather, game instances) in a way that would be reusable between them
  def live_common do
    quote do
      use DboxWeb, :live_view

      def handle_params(%{"room_code" => room_code, "user_name" => user_name}, _uri, socket) do
        topic = "room:#{room_code}"
        DboxWeb.Endpoint.subscribe(topic)
        DboxWeb.PlayerTracker.track(self(), topic, user_name)
        socket = socket
          |> assign(:user_name, user_name)
          |> assign(:room_code, room_code)
        {:noreply, socket}
      end

      def handle_info(%{event: "disconnect", payload: %{reason: reason}}, socket) do
        # The user session is cleaned up by the controller, so we just have to take care of redirecting here
        socket = socket |> assign(:internal_nav, true)
        {:noreply, push_navigate(socket, to: ~p"/?disconnect=#{true}&reason=#{reason}")}
      end
      def handle_info(%{event: "to-client", payload: _payload}, socket), do: {:noreply, socket}
      def handle_info({:join, _username, _meta}, socket), do: {:noreply, socket}
      def handle_info({:leave, _username, _meta}, socket), do: {:noreply, socket}
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/live_view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
