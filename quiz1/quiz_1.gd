extends Control

@onready var DisplayText = $Label
@onready var ListItem = $ItemList
@onready var BackBUtton = $Button
@onready var SubmitButton = $SubmitButton
@onready var CountDownLabel = $CountDownLabel
@onready var CountDownTimer = $CountDownTimer
@onready var ConfirmBackDialog = $ConfirmationDialog
@onready var soal_label = $SoalLabel
@onready var BackToMenuButton = $Back2MainMenu

var current_question = 1
var total_question = 10
var items: Array = []
var item: Dictionary
var index_item: int = 0
var correct: float = 0
var answer_selected: bool = false
var selected_answer_index: int = -1
var time_remaining: int = 60 * 60  # 60 menit = 3600 detik
var gemini_api

const GeminiAPI = preload("res://GeminiAPI.gd")

func _ready():
	gemini_api = GeminiAPI.new()
	add_child(gemini_api)
	gemini_api.gemini_response_received.connect(on_gemini_response)
	items = read_json_file("res://json/Question.json")
	ConfirmBackDialog.hide()
	update_timer_label()
	CountDownTimer.timeout.connect(_on_count_down_timer_timeout)
	CountDownTimer.start()
	if items.is_empty():
		DisplayText.text = "Gagal memuat pertanyaan."
	else:
		show_question(index_item)

func update_timer_label():
	var minutes = int(time_remaining / 60)
	var seconds = int(time_remaining % 60)
	var min_str := str(minutes).pad_zeros(2)
	var sec_str := str(seconds).pad_zeros(2)

	CountDownLabel.text = min_str + ":" + sec_str
	
	if time_remaining <= 300:
		CountDownLabel.modulate = Color.RED
	else:
		CountDownLabel.modulate = Color.WHITE

func refresh_scene():
	if index_item >= items.size():
		show_result()
	else:
		current_question = index_item + 1
		update_soal_label()
		show_question(index_item)

func show_result():
	ListItem.hide()
	SubmitButton.hide()
	CountDownTimer.stop()
	CountDownLabel.modulate = Color.GRAY
	
	var score = round(float(correct) / items.size() * 100)
	var greet: String
	if score >= 70:
		greet = "Selamat anda lolos"
	else:
		greet = "Anda tidak lolos"
	
	var prompt = "Seorang siswa menjawab kuis dengan nilai {score} dari 100. Berikan ulasan singkat yang memotivasi dan informatif. Jika nilai di bawah 60, berikan saran untuk meningkatkan diri. Jika nilai 60 atau lebih, berikan pujian.".format({"score": score})

	DisplayText.text = "{greet} nilai kamu adalah {score}".format({"greet": greet, "score": score})
	gemini_api.get_gemini_response(prompt)
	DisplayText.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	BackToMenuButton.show()

func on_gemini_response(text_review):
	# Fungsi ini akan dipanggil saat Gemini merespons
	DisplayText.text = text_review
	BackToMenuButton.show()

func show_question(index: int):
	ListItem.show()
	BackToMenuButton.hide()
	SubmitButton.hide()
	item = items[index_item]
	DisplayText.text = item.question
	ListItem.clear()
	var options = item.get("answer", [])
	for option in options:
		ListItem.add_item(option)

func read_json_file(filename):
	var file := FileAccess.open(filename, FileAccess.READ)
	if file == null:
		push_error("Gagal membuka file: %s" % filename)
		return []
	
	var text := file.get_as_text()
	var result : Variant = JSON.parse_string(text)
	
	if result == null:
		push_error("Gagal parse JSON")
		return []
		
	if typeof(result) == TYPE_ARRAY:
		return result
	else:
		push_error("Format JSON tidak sesuai (bukan array)")
		return []

func _on_kembali_pressed():
	ConfirmBackDialog.popup_centered()
	#get_tree().change_scene_to_file("res://loker/loker1.tscn")


func _on_item_list_item_selected(index):
	selected_answer_index = index
	SubmitButton.show()
	#var correct_index = item.get("correct_index", -1)
	#if index == correct_index:
		#correct += 1
		#print("jawaban benar")
	#else:
		#print("jawaban salah")
		#
	#index_item += 1
	#refresh_scene()


func _on_submit_button_pressed():
	if selected_answer_index == -1:
		return  # Tidak ada jawaban dipilih, abaikan

	var correct_index = item.get("correct_index", -1)
	if selected_answer_index == correct_index:
		correct += 1
		print("Jawaban benar")
	else:
		print("Jawaban salah")

	index_item += 1
	refresh_scene()

func update_soal_label():
	soal_label.text = "Soal %d/%d" % [current_question, total_question]

func _on_count_down_timer_timeout():
	time_remaining -= 1
	update_timer_label()

	if time_remaining <= 0:
		CountDownTimer.stop()
		show_result()


func _on_confirmation_dialog_confirmed():
	correct = 0
	index_item = 0
	selected_answer_index = -1
	time_remaining = 60 * 60  # Reset waktu 60 menit


	# Ganti scene ke awal
	get_tree().change_scene_to_file("res://loker/loker1.tscn")


func _on_back_2_main_menu_pressed():
	get_tree().change_scene_to_file("res://main_menu/main_menu.tscn")
