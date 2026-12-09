#!/usr/bin/env bash
# The stage: what a package or a zip holds, as committed, without what .distignore leaves out.
#
# Run with: tests/lib/bashunit tests/

source "$(dirname "${BASH_SOURCE[0]}")/fixtures.sh"

function set_up() {
    new_work
    make_project 1.0.0-dev
}
function tear_down() {
    drop_work
}

function test_a_project_that_distributes_no_composer_json_is_staged_without_a_vendor_folder() {
    printf '{"name": "owner/data", "require-dev": {"owner/tool": "^1.0"}}\n' >"$PROJECT/composer.json"
    printf '/composer.json\n' >"$PROJECT/.distignore"
    mkdir -p "$PROJECT/data"
    printf 'content\n' >"$PROJECT/data/file.txt"
    git -C "$PROJECT" add -A
    git -C "$PROJECT" commit -q -m "data and its tools"

    (cd "$PROJECT" && "$BT" stage "$WORK/staged" deb)

    assert_successful_code
    assert_file_exists "$WORK/staged/data/file.txt"
    assert_file_not_exists "$WORK/staged/composer.json"
    assert_directory_not_exists "$WORK/staged/vendor"
}
