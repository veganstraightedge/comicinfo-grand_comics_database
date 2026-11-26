require 'webrick'

# Answers Grand Comics Database API requests with the recorded responses in spec/fixtures, as the GCD would.
#
# A request not asking for JSON is refused, and so is one without the test User-Agent, so a passing
# spec shows both are sent.
class GrandComicsDatabaseServer
  USER_AGENT = 'ComicInfoGrandComicsDatabaseSpecs/1.0'.freeze

  # The fixture file each API path is answered with, by its path as sent, percent-encoding and all
  FIXTURES = {
    '/api/issue/911609/'                                        => 'issue_911609.json',
    '/api/series/name/Saga/issue/1/year/2012/'                  => 'issues_saga_1_2012.json',
    '/api/series/name/Spider-Man%2FDeadpool/issue/1/year/2016/' => 'issues_none.json'
  }.freeze

  def initialize fixtures_directory:
    @fixtures_directory = fixtures_directory
    @server = WEBrick::HTTPServer.new AccessLog:   [],
                                      BindAddress: '127.0.0.1',
                                      Logger:      WEBrick::Log.new(File::NULL),
                                      Port:        0
    @server.mount_proc('/') { |request, response| answer request, response }
  end

  def base_url = "http://127.0.0.1:#{port}/api/"

  def start
    @thread = Thread.new { @server.start }
  end

  def stop
    @server.shutdown
    @thread.join
  end

  private

  def port = @server.listeners.first.addr[1]

  def answer request, response
    return refuse response, status: 400 unless request.query['format'] == 'json'
    return refuse response, status: 403 unless request['User-Agent'] == USER_AGENT

    # WEBrick's own request.path is decoded, which would turn an escaped "/" into a real one
    fixture = FIXTURES[request.request_uri.path]
    return refuse response, status: 404 unless fixture

    respond response, fixture:
  end

  def refuse response, status:
    response.status = status
  end

  def respond response, fixture:
    path = File.join @fixtures_directory, fixture

    response.status          = 200
    response['Content-Type'] = 'application/json'
    response.body            = File.read path
  end
end
