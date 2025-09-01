require 'yaml'
require 'net/ssh'

module Ce_Config
	class Host
		def initialize(host_params)
			@name = host_params["name"]
			@user = host_params["user"]
			@hostname = host_params["host"]
			@password = host_params["password"]
		end

		# out: print restults to stdout or file
		def run_commands(commands, out=[])
			puts "Working on host: #{@name}"
			commands.each do |command|
				result = run_command(command)
				# result = run_command_on_channel(command)
				puts result
			end
		end

		def run_config_commands(commands)
			result = connect.exec "system-view" do |channel, stream, data|
				commands.each do |command|
					channel.send_data(command)
				end
			end


			# commands.each do |command|
			# 	puts command
			# 		c
			# 	end
			# 	puts result
			# end
		end



		# def run_command_on_channel(command)

		# 	open_channel.exec command do |ch, success|
		# 		abort "can't execute!" unless success

		# 		ch.on_data do |c, data|
		# 			#$stdout.print data
		# 			result = result + data
		# 			# sleep(0.1)
		# 			if data.end_with?("---- More ----")
		# 				ch.send_data(' ')
		# 			else
		# 				return result
		# 			end
		# 		end          

		# 	end
		# end

    def run_command(command)
      begin
        result = ""
				puts command
        channel = connect.open_channel do |ch|
          ch.exec command do |ch, success|
            abort "can't execute!" unless success

            ch.on_data do |c, data|
              #$stdout.print data
              result = result + data
              # sleep(0.1)
              if data.end_with?("---- More ----")
                ch.send_data(' ')
							else
								ch.send_data('dis int b')
              end
            end  
						
						ch.on_eof do |channel|
              $stdout.print "Completed command with eof: #{command}"
              return result

						end

            ch.on_close do
              $stdout.print "Completed command: #{command}"
							close_session()
							# connect.cleanup_channel(ch)
              return result
            end
          end
        end

        channel.wait
      rescue StandardError => e
        puts e.message
        return ""
      end
    end


		private
      def connect
        @connection = @connection || Net::SSH.start(@hostname, @user, password: @password) 
      end

			def close_session
				if @connection
					@connection.close
					@connection = nil
				end
			end

			def open_channel
				@channel = @channel || Net::SSH::Connection::Channel(connect)
			end

		def self.parse_hosts(host_group, hosts_file)
			hosts = YAML.load_file(File.join(Dir.pwd, hosts_file))
			return hosts[host_group]
			# host_group_hosts = []
			# hosts[host_group].each do |host|
			# 	host_group_hosts << host
			# end
			# return hosts
		end
	end
end