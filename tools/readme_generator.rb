# this script generates the main README.md file
# in Awesome Web Desktops repository by fetching the web desktops json

require 'json'
require 'rest-client'

def escape_markdown(text)
  text.gsub(/([\\|])/, '\\\\\1').gsub("\n", '<br>')
end

readme_file_name = '../README.md'
archived_file_name = '../archived.md'

remote_wd_list = JSON.parse(RestClient.get('https://raw.githubusercontent.com/syxanash/syxanash.github.io/refs/heads/development/src/resources/remote-desktops.json'))
local_readme_content = File.read(readme_file_name)
local_archived_content = File.read(archived_file_name)

archived_header = local_archived_content.match(/^.*?\|---\|/m)[0]

readme_header = local_readme_content.match(/^.*?\|---\|---\|---\|/m)[0]
readme_footer = local_readme_content.match(/## Archived\n*.*?$/m)[0]

readme_links_table = ''
archived_links_table = ''

main_list_updated = false
archived_list_updated = false

remote_wd_list.select { |remote_wd| remote_wd['archive'].empty? }.each do |remote_wd|
  escaped_website_name = escape_markdown(remote_wd['name'])
  escaped_website_url = escape_markdown(remote_wd['url'])

  main_list_updated ||= !local_readme_content.include?(escaped_website_url)

  readme_links_table += "[#{escaped_website_name}](#{remote_wd['url']}) |"

  readme_links_table += if remote_wd['source'].empty?
                          ' ![locked](assets/locked.png) private |'
                        else
                          " [![open](assets/open.png) available](#{remote_wd['source']}) |"
                        end

  readme_links_table += " #{escape_markdown(remote_wd['notes'])} |" unless remote_wd['notes'].empty?

  readme_links_table += "\n"
end

readme_file_content = "#{readme_header}\n#{readme_links_table}\n#{readme_footer}\n"
File.write(readme_file_name, readme_file_content)

remote_wd_list.reject { |remote_wd| remote_wd['archive'].empty? }.each do |remote_wd|
  escaped_website_name = escape_markdown(remote_wd['name'])
  escaped_website_url = escape_markdown(remote_wd['archive'])

  archived_list_updated ||= !local_archived_content.include?(escaped_website_url)

  archived_links_table += "[#{escaped_website_name}](#{remote_wd['archive']}) |\n"
end

archived_file_content = "#{archived_header}\n#{archived_links_table}"
File.write(archived_file_name, archived_file_content)

if main_list_updated
  puts 'List has been updated!'
else
  puts 'Nothing to update on the main list...'
end

puts 'Some entries were archived!' if archived_list_updated
