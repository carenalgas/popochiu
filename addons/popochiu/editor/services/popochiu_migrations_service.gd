@tool
class_name PopochiuMigrationsService
extends RefCounted
# Runs versioned project migrations and owns the migration UI/state for one editor session.
# Editor-only; migration steps stay under migration/, while file/text helpers stay in
# PopochiuMigrationHelper.

var _migrations_to_execute: Array[PopochiuMigration] = []
var _migrations_panel: PopochiuEditorUIHelper.MigrationsPanel = null
var _migrations_popup: AcceptDialog = null


#region Public #####################################################################################
## If there are migrations available with a higher number then the last one
## applied to the project, apply them all in order.
func do_migrations() -> void:
	if PopochiuMigrationHelper.is_empty_project():
		PopochiuMigrationHelper.update_user_migration_version(
			PopochiuMigrationHelper.get_migrations_count()
		)
		await PopochiuEditorUIHelper.frame_processed()
		return
	
	if not PopochiuMigrationHelper.is_migration_needed():
		await PopochiuEditorUIHelper.frame_processed()
		return
	
	_migrations_panel = PopochiuEditorUIHelper.MIGRATIONS_PANEL_SCENE.instantiate()
	_migrations_popup = await PopochiuEditorUIHelper.show_migrations(_migrations_panel)
	_migrations_popup.hide()
	
	# Get the list of migrations to apply
	for idx: int in PopochiuMigrationHelper.get_migrations_count():
		# Migration classes are located at "res://addons/popochiu/migration/migrations/*.gd"
		var migration: PopochiuMigration = load(
			PopochiuMigrationHelper.MIGRATIONS_PATH.path_join("popochiu_migration_%d.gd" % (idx + 1))
		).new()
		
		if not migration.is_migration_needed():
			continue
		
		_migrations_to_execute.append(migration)
		await _migrations_panel.add_migration(migration)
		
		migration.step_started.connect(_migrations_panel.start_step)
		migration.step_completed.connect(_migrations_panel.update_steps)
	
	if _migrations_to_execute.is_empty():
		_migrations_popup.queue_free()
		return
	
	_migrations_popup.get_ok_button().text = "Run migrations"
	_migrations_popup.confirmed.connect(_run_migrations)
	_migrations_popup.canceled.connect(
		func () -> void:
			PopochiuEditorServices.signal_bus.migrations_done.emit()
			_migrations_popup.queue_free()
	)
	_migrations_popup.show()
	
	await PopochiuEditorServices.signal_bus.migrations_done


func reset() -> void:
	var had_popup := is_instance_valid(_migrations_popup)
	if had_popup:
		_migrations_popup.queue_free()
		PopochiuEditorServices.signal_bus.migrations_done.emit()
	_migrations_popup = null
	_migrations_panel = null
	_migrations_to_execute.clear()


#endregion

#region Private ####################################################################################
func _run_migrations() -> void:
	_migrations_popup.confirmed.disconnect(_run_migrations)
	_migrations_popup.get_ok_button().text = "OK"
	_migrations_popup.get_ok_button().disabled = true
	# Make the popup visible again so devs can see the progress on the migrations' steps
	_migrations_popup.popup()
	
	PopochiuLogHelper.print_normal("Processing Popochiu Migrations")
	var should_reload := false
	for migration: PopochiuMigration in _migrations_to_execute:
		var user_migration_version := PopochiuMigrationHelper.get_user_migration_version()
		# adding 1 to user migration version to match with the migration that needs to be done
		var migration_version := user_migration_version + 1
		if not await PopochiuMigration.run_migration(migration, migration_version):
			PopochiuLogHelper.print_error(
				"Something went wrong while executing Migration %d" % migration_version
			)
			break
		should_reload = should_reload or migration.is_reload_required()
		await _migrations_popup.get_tree().create_timer(1.0).timeout
	
	if should_reload:
		_migrations_panel.reload_label.show()
	
	_migrations_popup.get_ok_button().disabled = false
	_migrations_popup.confirmed.connect(
		func () -> void:
			if should_reload:
				EditorInterface.restart_editor(false)
			else:
				PopochiuEditorServices.signal_bus.migrations_done.emit()
				_migrations_popup.queue_free()
	)


#endregion
