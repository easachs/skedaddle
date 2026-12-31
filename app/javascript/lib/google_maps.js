let loading

// Loads Google Maps once, the first time something on the page needs it.
export function loadGoogleMaps() {
  loading ||= new Promise((resolve, reject) => {
    const key = document.querySelector("meta[name='google-maps-key']")?.content
    if (!key) return reject(new Error("There is no Google Maps key"))

    window.googleMapsLoaded = () => resolve(window.google.maps)
    const script = document.createElement("script")
    const params = new URLSearchParams({ key, v: "weekly", loading: "async", callback: "googleMapsLoaded" })
    script.src = `https://maps.googleapis.com/maps/api/js?${params}`
    script.onerror = () => reject(new Error("Google Maps did not load"))
    document.head.append(script)
  })

  return loading
}
