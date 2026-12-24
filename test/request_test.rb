# frozen_string_literal: true

require_relative "test_helper"

class RequestTest < Minitest::Test
  def test_simple_get
    resp = Wreq.get("https://httpbun.com/get")
    assert_equal 200, resp.status
    assert resp.success?
    refute resp.text.empty?
  end

  def test_get_with_headers
    resp = Wreq.get("https://httpbun.com/headers",
      headers: { "X-Test-Header" => "hello" })
    assert_equal 200, resp.status
    body = resp.json
    assert_equal "hello", body["headers"]["X-Test-Header"]
  end

  def test_post_json
    resp = Wreq.post("https://httpbun.com/post",
      json: { "name" => "wreq", "version" => 1 })
    assert_equal 200, resp.status
    body = resp.json
    data = body["json"] || JSON.parse(body["data"])
    assert_equal "wreq", data["name"]
  end

  def test_post_form
    resp = Wreq.post("https://httpbun.com/post",
      form: { "key" => "value" })
    assert_equal 200, resp.status
    body = resp.json
    assert_equal "value", body["form"]["key"]
  end

  def test_query_params
    resp = Wreq.get("https://httpbun.com/get",
      query: { "foo" => "bar", "baz" => "qux" })
    assert_equal 200, resp.status
    body = resp.json
    assert_equal "bar", body["args"]["foo"]
    assert_equal "qux", body["args"]["baz"]
  end

  def test_query_params_append_to_existing_query
    resp = Wreq.get("https://httpbun.com/get?foo=bar", query: { "baz" => "qux" })
    assert_equal({ "foo" => "bar", "baz" => "qux" }, resp.json["args"])
  end

  def test_head_request
    resp = Wreq.head("https://httpbun.com/any")
    assert_equal 200, resp.status
  end

  def test_options_request
    resp = Wreq.options("https://httpbun.com/any")
    assert_equal 200, resp.status
    assert_equal "OPTIONS", resp.json["method"]
  end

  def test_put_request
    resp = Wreq.put("https://httpbun.com/put",
      body: "test body")
    assert_equal 200, resp.status
    body = resp.json
    assert_equal "test body", body["data"]
  end

  def test_delete_request
    resp = Wreq.delete("https://httpbun.com/delete")
    assert_equal 200, resp.status
  end

  def test_patch_request
    resp = Wreq.patch("https://httpbun.com/patch",
      json: { "patched" => true })
    assert_equal 200, resp.status
  end

  def test_bearer_auth
    resp = Wreq.get("https://httpbun.com/bearer/test-token-123",
      bearer: "test-token-123")
    assert_equal 200, resp.status
  end

  def test_basic_auth
    resp = Wreq.get("https://httpbun.com/basic-auth/user/pass",
      basic: ["user", "pass"])
    assert_equal 200, resp.status
  end

  def test_headers_with_mixed_types
    resp = Wreq.get("https://httpbun.com/headers",
      headers: { :"X-Symbol" => 99, "X-Nil" => nil, "X-Str" => "ok" })
    assert_equal 200, resp.status
    body = resp.json
    assert_equal "99", body["headers"]["X-Symbol"]
    assert_nil body["headers"]["X-Nil"]
    assert_equal "ok", body["headers"]["X-Str"]
  end

  def test_headers_override_emulation_defaults
    custom_ua = "MyCustomAgent/1.0"
    resp = Wreq.get("https://httpbun.com/headers",
      emulation: "chrome_145",
      headers: { "User-Agent" => custom_ua })
    assert_equal 200, resp.status
    body = resp.json
    assert_equal custom_ua, body["headers"]["User-Agent"]
  end

  def test_default_headers_false_sends_only_request_headers
    client = Wreq::Client.new(emulation: "chrome_145", user_agent: "MyCustomAgent/1.0", headers: { "X-Client" => "1" })

    defaults = client.get("https://httpbun.com/headers").json["headers"]
    assert_equal "?1", defaults["Sec-Fetch-User"]
    assert_equal "1", defaults["X-Client"]

    headers = client.get("https://httpbun.com/headers",
      default_headers: false,
      headers: { "Sec-Fetch-Dest" => "script" }).json["headers"]
    assert_equal "script", headers["Sec-Fetch-Dest"]
    %w[Sec-Fetch-User Upgrade-Insecure-Requests Sec-Ch-Ua User-Agent X-Client].each do |name|
      assert_nil headers[name], name
    end
  end
end
