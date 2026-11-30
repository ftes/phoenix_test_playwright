defmodule PhoenixTest.Playwright.CookieArgs do
  @moduledoc false

  alias Plug.Conn
  alias Plug.Session

  @type cookie :: [
          {:domain, binary()}
          | {:encrypt, boolean()}
          | {:http_only, boolean()}
          | {:max_age, integer()}
          | {:name, binary()}
          | {:path, binary()}
          | {:same_site, binary()}
          | {:secure, boolean()}
          | {:sign, boolean()}
          | {:url, binary()}
          | {:value, binary() | map()}
        ]

  @type playwright_cookie_args :: %{
          :name => binary(),
          :value => binary(),
          optional(:domain) => binary(),
          optional(:expires) => integer(),
          optional(:httpOnly) => boolean(),
          optional(:path) => binary(),
          optional(:sameSite) => binary(),
          optional(:secure) => boolean(),
          optional(:url) => binary()
        }

  @playwright_cookie_fields [:domain, :expires, :http_only, :name, :path, :same_site, :secure, :url, :value]

  @doc """
  Converts the cookie kw list into a map suitable for posting
  """
  @spec from_cookie(cookie(), String.t() | nil) :: playwright_cookie_args()
  def from_cookie(cookie, base_url \\ nil) do
    cookie
    |> Keyword.update(:value, "", &plug_cookie_value(cookie, &1))
    |> to_playwright_cookie(base_url)
  end

  @doc """
  Converts the session cookie kw list (with value that is a map) into a map suitable for posting
  """
  @spec from_session_options(cookie(), Keyword.t(), String.t() | nil) :: playwright_cookie_args()
  def from_session_options(cookie, session_options, base_url \\ nil) do
    cookie
    |> Keyword.update(:value, "", &session_cookie_value(&1, session_options))
    |> Keyword.put_new(:name, session_options[:key])
    |> to_playwright_cookie(base_url)
  end

  # The value as Plug signs or encrypts it, per the cookie's options.
  defp plug_cookie_value(cookie, value) do
    opts = Keyword.take(cookie, [:domain, :encrypt, :extra, :http_only, :max_age, :path, :secure, :sign, :same_site])
    name = cookie[:name]
    Conn.put_resp_cookie(pseudo_conn(), name, value, opts).resp_cookies[name].value
  end

  # The session cookie's value for a session holding the map `value`.
  defp session_cookie_value(value, session_options) do
    name = session_options[:key]

    %Conn{cookies: %{^name => cookie_value}} =
      pseudo_conn()
      |> Session.call(Session.init(session_options))
      |> Conn.fetch_session()
      |> then(&Enum.reduce(value, &1, fn {key, val}, conn -> Conn.put_session(conn, key, val) end))
      |> Conn.fetch_cookies(signed: [name], encrypted: [name])
      |> Conn.send_resp(200, "")

    cookie_value
  end

  defp to_playwright_cookie(cookie, base_url) do
    cookie
    |> ensure_url_or_domain_path(base_url)
    |> put_expires_if_max_age()
    |> Keyword.take(@playwright_cookie_fields)
    |> Map.new(&playwright_cookie_field/1)
  end

  # Playwright takes a url, or a domain and path. Without a url or domain, a cookie goes to the
  # session's `base_url` (else phoenix_test's): its origin, as a url's path would scope the cookie
  # to it, or its host for a cookie with a path. A domain's path defaults to `/`.
  defp ensure_url_or_domain_path(cookie, base_url) do
    cond do
      cookie[:url] ->
        cookie

      cookie[:domain] ->
        Keyword.put_new(cookie, :path, "/")

      cookie[:path] ->
        uri = base_uri(base_url)
        cookie |> Keyword.put(:domain, uri.host) |> Keyword.put_new(:secure, uri.scheme == "https")

      true ->
        Keyword.put(cookie, :url, URI.to_string(%{base_uri(base_url) | path: nil, query: nil, fragment: nil}))
    end
  end

  defp base_uri(base_url), do: URI.parse(base_url || Application.fetch_env!(:phoenix_test, :base_url))

  # A conn just complete enough for Plug to sign, encrypt and send cookies.
  defp pseudo_conn do
    otp_app = Application.get_env(:phoenix_test, :otp_app)
    endpoint = Application.get_env(:phoenix_test, :endpoint)
    secret_key_base = Application.get_env(otp_app, endpoint)[:secret_key_base]

    %Conn{
      adapter: {PhoenixTest.Playwright.CookieArgs.PseudoAdapter, nil},
      owner: self(),
      remote_ip: {127, 0, 0, 1},
      secret_key_base: secret_key_base
    }
  end

  defp playwright_cookie_field({:http_only, value}), do: {:httpOnly, value}
  defp playwright_cookie_field({:same_site, value}), do: {:sameSite, normalize_same_site(value)}
  defp playwright_cookie_field(field), do: field

  defp normalize_same_site(value) when value in [:strict, "strict"], do: "Strict"
  defp normalize_same_site(value) when value in [:lax, "lax"], do: "Lax"
  defp normalize_same_site(value) when value in [:none, "none"], do: "None"
  defp normalize_same_site(value), do: value

  defp put_expires_if_max_age(cookie) do
    if max_age = Keyword.get(cookie, :max_age) do
      expires = DateTime.utc_now() |> DateTime.shift(second: max_age) |> DateTime.to_unix()
      Keyword.put(cookie, :expires, expires)
    else
      cookie
    end
  end
end

defmodule PhoenixTest.Playwright.CookieArgs.PseudoAdapter do
  @moduledoc false
  def send_resp(_, _, _, _) do
    {:ok, "", ""}
  end
end
