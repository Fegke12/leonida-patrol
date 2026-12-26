return {
    version = "0.2.0-alpha",
    storage = "vcpdfr_alpha_2",
    schema = 1,
    limits = {records = 24, reports = 24, shifts = 10, calls = 16, diagnostics = 12},
    page = 7,
    persistenceDelay = 2,
    retryDelay = 30,
    idleClose = 3,
    categories = {
        {name="traffic", priority=3, ids="traffic expired suspended"},
        {name="traffic", priority=2, ids="dui reckless hitrun racing driveoff accident"},
        {name="traffic", priority=1, ids="wrongway"},
        {name="crime", priority=2, ids="stolen fugitive dealing"},
        {name="emergency", priority=1, ids="pursuit robbery shooter weapon roadrage"},
        {name="public", priority=3, ids="shoplift drunk disturbance suspicious trespass"},
    },
}
