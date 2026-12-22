.pragma library
// Where the text adventure is, by the hour.

function room(hour) {
    if (hour >= 6 && hour < 12) return { name: "Meadow", text: "You are in a sunny meadow." };
    if (hour >= 12 && hour < 18) return { name: "Pocket", text: "You are in a dark pocket." };
    if (hour >= 18 && hour < 22) return { name: "Tavern", text: "You are in a warm tavern." };
    return { name: "Cave", text: "You are in a quiet cave." };
}
