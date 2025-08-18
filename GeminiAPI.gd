extends Node

const API_KEY = "AIzaSyDS9SOuB1cvC3ttMx9oVC1_zMvLbHqRZdk"
const API_URL = "https://us-east1-aiplatform.googleapis.com/v1beta1/projects/kerjaquest/locations/us-east1/publishers/google/models/gemini-pro:generateContent"

var http_request = HTTPRequest.new()

func _ready():
	add_child(http_request)
	http_request.request_completed.connect(_on_request_completed)

func get_gemini_response(prompt_text):
	var headers = [
		"Content-Type: application/json"
	]
	
	var body = {
	"contents": [
		{
			"parts": [
				{
					"text": prompt_text
				}
			]
		}
	]
}

	var query_params = "?key=%s" % API_KEY
	var full_url = API_URL + query_params
	var body_json = JSON.stringify(body)
	
	http_request.request(full_url, headers, HTTPClient.METHOD_POST, body_json)
	
func _on_request_completed(result, response_code, headers, body):
	if response_code == 200:
		var response_json = JSON.parse_string(body.get_string_from_utf8())
		if response_json.has("candidates"):
			var generated_text = response_json.candidates[0].content.parts[0].text
			print("Gemini Response: ", generated_text)
			emit_signal("gemini_response_received", generated_text)
		else:
			print("Failed to get a valid response from Gemini.")
			emit_signal("gemini_response_received", "Error: No response.")
	else:
		print("HTTP Request Failed with code: ", response_code)
		print("Error body: ", body.get_string_from_utf8())
		emit_signal("gemini_response_received", "Error: HTTP Request Failed.")

signal gemini_response_received(response)
