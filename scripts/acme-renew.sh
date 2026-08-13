services=(
  acme-order-renew-ads.demtah.top.service 
  acme-order-renew-jellyfin.demtah.top.service 
  acme-order-renew-radarr.demtah.top.service
  acme-order-renew-bazarr.demtah.top.service 
  acme-order-renew-lidarr.demtah.top.service 
  acme-order-renew-readarr.demtah.top.service
  acme-order-renew-cloud.demtah.top.service 
  acme-order-renew-listen.demtah.top.service 
  acme-order-renew-read.demtah.top.service
  acme-order-renew-eat.demtah.top.service 
  acme-order-renew-music.demtah.top.service 
  acme-order-renew-seer.demtah.top.service
  acme-order-renew-flaresolverr.demtah.top.service 
  acme-order-renew-photo.demtah.top.service 
  acme-order-renew-sonarr.demtah.top.service
  acme-order-renew-git.demtah.top.service 
  acme-order-renew-prowlarr.demtah.top.service 
  acme-order-renew-yt.demtah.top.service
  acme-order-renew-home.demtah.top.service 
  acme-order-renew-qbit.demtah.top.service
)

for service in "${services[@]}"; do
  ssh root@nassie.ts -t systemctl restart "$service"
done
