---
title: "GitLab Releases"
---

GitLab has three different release types:

1. **[Monthly release](/handbook/engineering/releases/monthly-releases/)**: A GitLab version (XX.YY.0) that [is published on the 3rd Thursday of every month](https://about.gitlab.com/releases/), containig new features, bug fixes and performance improvements from from many successful [deployments on GitLab.com](/handbook/engineering/deployments-and-releases/deployments/). From this monthly release, [patch releases](/handbook/engineering/releases/patch-releases/) are created as needed.
1. **[Patch release](/handbook/engineering/releases/patch-releases/)**: Patches addressing bug and vulnerabilities per the [GitLab Maintenance policy](https://docs.gitlab.com/policy/maintenance/).
1. **[Internal release](/handbook/engineering/releases/internal-releases/)**: Private releases reserved for delivering high-severity fixes to GitLab single-tenant SaaS instances like GitLab Dedicated within [remediation SLAs](/handbook/security/product-security/vulnerability-management/sla/).

## Terminology

* **[Maintenance policy](https://docs.gitlab.com/policy/maintenance/)**: Describes in detail the release pace of our major, minor and patch releases for self-managed users. The major release yearly cadence was defined [after an all stakeholder discussion](https://gitlab.com/gitlab-com/Product/issues/50).
* **Upcoming version**: [New GitLab release](https://about.gitlab.com/releases/) (XX.YY.0) being developed.
* **Maintained versions**: GitLab versions covered by the [maintenance policy](https://docs.gitlab.com/policy/maintenance/#maintained-versions)
* **[Backports](/handbook/engineering/releases/backports/)**: Bug or security fixes from a recent version applied to an older version.
* **[Stable branches](/handbook/engineering/releases/stable_branches/)**: Source of the GitLab release packages delivered to GitLab customers.
* **[Auto-deploy](/handbook/engineering/deployments-and-releases/deployments/)**: GitLab process to deploy application changes to GitLab.com
* **[Release managers](https://about.gitlab.com/community/release-managers/)**: DRI's to deliver GitLab releases and performing deployments to GitLab.com

### Links

* [Release Manager schedule](https://about.gitlab.com/community/release-managers/)
* [How to reach the Release and Deploy team?](/handbook/engineering/infrastructure-platforms/gitlab-delivery/delivery/#reaching-our-team)
