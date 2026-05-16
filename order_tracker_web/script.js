document.addEventListener('DOMContentLoaded', () => {
    const trackBtn = document.getElementById('trackBtn');
    const orderIdInput = document.getElementById('orderIdInput');
    const displayOrderId = document.getElementById('displayOrderId');
    const openMapBtn = document.getElementById('openMapBtn');
    const deliveryAddress = document.getElementById('deliveryAddress');
    const trackingResult = document.getElementById('trackingResult');

    // Function to "Track" order
    const handleTrack = () => {
        const id = orderIdInput.value.trim();
        if (!id) return;

        // Visual feedback
        trackBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Tracking...';
        trackBtn.disabled = true;

        setTimeout(() => {
            displayOrderId.textContent = id;
            trackBtn.innerHTML = 'Track Now';
            trackBtn.disabled = false;
            
            // Re-trigger animation
            trackingResult.style.animation = 'none';
            trackingResult.offsetHeight; // Trigger reflow
            trackingResult.style.animation = 'fadeInUp 0.8s ease-out 0s both';
            
            console.log(`Tracking order: ${id}`);
        }, 1000);
    };

    trackBtn.addEventListener('click', handleTrack);

    // Support Enter key
    orderIdInput.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') handleTrack();
    });

    // Open Map Functionality
    openMapBtn.addEventListener('click', () => {
        const address = deliveryAddress.textContent;
        const googleMapsUrl = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}`;
        window.open(googleMapsUrl, '_blank');
    });

    // Subtle parallax effect on scroll
    window.addEventListener('scroll', () => {
        const scrolled = window.pageYOffset;
        const overlay = document.querySelector('.background-overlay');
        overlay.style.transform = `translateY(${scrolled * 0.3}px)`;
    });
});
