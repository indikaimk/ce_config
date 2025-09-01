module Ce_Config::Plugins
  class user
    def initialize(host, user_params)

    end

    def check()
      command = "dis local-user username #{user_params["username"]}"
    end
  end
end