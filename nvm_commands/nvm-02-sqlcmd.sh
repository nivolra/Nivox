#!/usr/bin/env bash

# ---------
#
# List of commands:
#  - sql-init
#  - sql-override
#  - sql-shutdown
#
# Ideas:
#  - Provide developers with a quick way to deploy a local SQL testing environment.
#  - Let them reset their current environment to a clean state.
#
# Known Limits:
#  - Cannot read arguments (yet).
#
# Examples:
#  - sql-init
#  - sql-override
#  - sql-shutdown
#
# Authors:
#   - Nivolra al. "Olsen"
#
# ---------

function sql-init() {

	local image="mariadb:lts"
	local container_name="sql-server"

	if ! _check_dep "podman"; then
		_err_message "Missing dependency! Aborting."
		return 1
	fi

	if podman container exists "$container_name"; then
		_err_message "Container $container_name already exists. Aborting."
		return 1
	else
		_ok_message "Created new container."
	fi

	if ! podman pull "docker.io/$image"; then
		_err_message "Couldn't pull $image. Aborting."
		return 1
	else
		_ok_message "Pulled image from docker.io."
	fi

	_deploy_container

}

function sql-override() {

	local image="mariadb:lts"
	local container_name="sql-server"
	
	if ! _check_dep "podman"; then
		_err_message "Missing dependency! Aborting."
		return 1
	fi

	if ! podman container exists "$container_name"; then
		_err_message "Container doesn't exist!"
		return 1
	else
		_info_message "Existing container found."
		
		if ! podman rm -f "$container_name"; then
			_err_message "Couldn't remove container $container_name. Aborting."
			return 1
		fi
	fi

	if ! podman pull "docker.io/$image"; then
		_err_message "Couldn't pull $image. Aborting." 
		return 1
	fi

	_deploy_container

}

function sql-shutdown() {

	local container_name="sql-server"

	if ! _check_dep "podman"; then
		_err_message "Missing dependency! Aborting."
		return 1
	fi

	if podman container exists "$container_name"; then
		_info_message "Stopping Container..."
		
		if ! podman container stop "$container_name"; then
			_err_message "Couldn't stop container!"
			return 1
		else
			_ok_message "Container has been shut down."
		fi
	else
		_err_message "Container $container_name not found!"
		return 1
	fi
}

function sql-help() { :; }

# ---------------
# --- HELPERS ---

function _ok_message() {
	
	local -r WHITE=$'\033[0;37m'
	local -r GREEN=$'\033[0;32m'
	local -r RESET=$'\033[0m'
	
	printf "%sok> %s%s %s\n" \
		"${GREEN}" "${WHITE}" "$1" "${RESET}"
}

function _info_message() {
	
	local -r WHITE=$'\033[0;37m'
	local -r YELLOW=$'\033[0;33m'
	local -r RESET=$'\033[0m'
	
	printf "%sinfo> %s%s %s\n" \
		"${YELLOW}" "${WHITE}" "$1" "${RESET}"
}

function _err_message() {
	
	local -r WHITE=$'\033[0;37m'
	local -r RED=$'\033[0;31m'
	local -r RESET=$'\033[0m'
	
	printf "%serr> %s%s %s\n" \
		"${RED}" "${WHITE}" "$1" "${RESET}"
}

function _deploy_container() {

	if ! podman run --detach --name "$container_name" --env MARIADB_ALLOW_EMPTY_ROOT_PASSWORD=1 -p 127.0.0.1:3306:3306 "$image"; then
		_err_message "Couldn't deploy $container_name. Aborting."
		return 1
	else
		_ok_message "MariaDB is successfully deployed!"
		_info_message "Don't forget to shutdown the container with 'sql-shutdown' once you're done."
	fi

}

function _check_dep() { 

	local program="$1"

	if ! command -v "$program" &> /dev/null; then
		_err_message "$program isn't installed."
		return 1
	else
		_ok_message "Found installation in $(command -v "$program")!"
	fi
 
}
