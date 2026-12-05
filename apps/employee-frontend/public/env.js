(function(window) {
    window["env"] = window["env"] || {};
    // API calls go to /emp/api/... on the same host; nginx forwards them privately to the backend (ACI)
    window["env"]["API_BASE_URL"] = "/emp";
})(this);
