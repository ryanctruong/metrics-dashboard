from datetime import datetime, timezone

import google.auth
from google.auth.transport.requests import AuthorizedSession

def get_cloud_run_health(project_id, regions):
    credentials, _ = google.auth.default(
        scopes=["https://www.googleapis.com/auth/cloud-platform"]
    )
    services = []
    with AuthorizedSession(credentials) as session:
        for region in regions:
            url = (
                f"https://run.googleapis.com/v2/projects/{project_id}"
                f"/locations/{region}/services"
            )
            params = {"pageSize": 100}
            while True:
                response = session.get(url, params=params, timeout=15)
                response.raise_for_status()
                page = response.json()
                if page.get("unreachable"):
                    raise RuntimeError("Cloud Run regions could not be reached")
                for service in page.get("services", []):
                    condition = service.get("terminalCondition", {})
                    state = condition.get("state", "STATE_UNSPECIFIED")
                    healthy = {
                        "CONDITION_SUCCEEDED": True,
                        "CONDITION_FAILED": False,
                    }.get(state)
                    services.append({
                        "name": service["name"].rsplit("/", 1)[-1],
                        "region": region,
                        "url": service.get("uri"),
                        "healthy": healthy,
                        "state": state,
                        "reconciling": service.get("reconciling", False),
                        "message": condition.get("message"),
                        "last_transition_time": condition.get("lastTransitionTime"),
                    })
                token = page.get("nextPageToken")
                if not token:
                    break
                params = {"pageSize": 100, "pageToken": token}
    return {
        "cloud_run_services": sorted(services, key=lambda s: (s["region"], s["name"])),
        "cloud_run_health_checked_at": datetime.now(timezone.utc).isoformat(),
    }
