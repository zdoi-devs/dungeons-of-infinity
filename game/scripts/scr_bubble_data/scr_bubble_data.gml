// Values of the "ALttP Bubbles" QoL option, taken from A Link to the Past.

#macro BUBBLE_POSE_TIME 2 // Frames until the sparks jump to the next places

// Where the sparks are, from the middle of the face. After the last pose, the next spark is where the first one was
global.bubble_spark_x = [[0, -5, 5, 0], [-1, 5, -5, 1], [-3, 5, -5, 3], [-4, 4, -4, 4], [3, -5, 5, -3], [1, -5, 5, -1]];
global.bubble_spark_y = [[-5, 0, 0, 5], [-5, -1, 1, 5], [-5, -3, 3, 5], [-4, -4, 4, 4], [-5, -3, 3, 5], [-5, -1, 1, 5]];
