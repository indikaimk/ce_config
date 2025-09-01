require_relative 'host'
require 'io/console'

module Ce_Config
  class CLI
    # commands_file: ARGV[1]
    # params: ARGV[2..-1]
    def self.run(commands_file, hosts_file, params)
      host_group = self.get_host_group(commands_file) 
      commands = self.get_commands(commands_file)
      hosts = Host.parse_hosts(host_group, hosts_file)
      password = find_params(params, "--ask-pass") ? self.ask_pass() : nil
      config_mode = self.is_config_mode(commands_file)

      hosts.each do |host_params|
        if password
          host_params["password"] = password
        end
        host = Host.new(host_params)
        if config_mode
          host.run_config_commands(commands)
        else
          host.run_commands(commands)
        end
      end
      puts host_group
    end

    def self.get_host_group(file)
      host_group = YAML.load_file(File.join(Dir.pwd, file))["host_group"]
      return host_group
    end

    # commands directive
    def self.get_commands(file)
      commands = YAML.load_file(File.join(Dir.pwd, file))["commands"]
      return commands
    end

    def self.is_config_mode(file)
      config_mode = YAML.load_file(File.join(Dir.pwd, file))["config_mode"]
    end

    # ask for password
    def self.ask_pass
      # puts "SSH Password?"
      password = IO::console.getpass "Enter Password: "
    end

    def self.find_params(params, search_string)
      params.each do |param|
        if param.start_with? search_string
          return param
        end
      end
      return nil # If search string not found
    end
  end
end