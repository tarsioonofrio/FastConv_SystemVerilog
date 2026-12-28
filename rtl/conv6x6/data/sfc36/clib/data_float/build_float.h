#ifndef C_BUILD_FLOAT_H
#define C_BUILD_FLOAT_H

const float mc1t[10*8] = {
	0f, 1f, 1f, 1f, 1f, 1f, 1f, 0f,
	0f, 1f, 1f, 0f, -1f, -1f, 0f, 0f,
	0f, 0f, -1f, -1f, 0f, 1f, 1f, 0f,
	0f, 1f, 0f, -1f, -1f, 0f, 1f, 0f,
	0f, 1f, 0f, -1f, 1f, 0f, -1f, 0f,
	0f, 0f, -1f, 1f, 0f, -1f, 1f, 0f,
	0f, 1f, -1f, 0f, 1f, -1f, 0f, 0f,
	0f, 1f, -1f, 1f, -1f, 1f, -1f, 0f,
	1f, 0f, 0f, 0f, 0f, 0f, -1f, 0f,
	0f, -1f, 0f, 0f, 0f, 0f, 0f, 1f
};
const float mb1[10*3] = {
	1f, 1f, 1f,
	0f, 1f, 1f,
	1f, 1f, 0f,
	1f, 0f, -1f,
	1f, 0f, -1f,
	1f, -1f, 0f,
	0f, 1f, -1f,
	1f, -1f, 1f,
	1f, 0f, 0f,
	0f, 0f, 1f
};
const float ma1t[6*10] = {
	1f, 2f, -1f, -1f, 1f, 1f, -2f, -1f, 1f, 0f,
	1f, 1f, 1f, -2f, -2f, 1f, 1f, 1f, 0f, 0f,
	1f, -1f, 2f, -1f, 1f, -2f, 1f, -1f, 0f, 0f,
	1f, -2f, 1f, 1f, 1f, 1f, -2f, 1f, 0f, 0f,
	1f, -1f, -1f, 2f, -2f, 1f, 1f, -1f, 0f, 0f,
	1f, 1f, -2f, 1f, 1f, -2f, 1f, 1f, 0f, 1f
};
const float mq1[10*2] = {
	1f, 6f,
	1f, 6f,
	-1f, 6f,
	-1f, 6f,
	-1f, 6f,
	1f, 6f,
	-1f, 6f,
	1f, 6f,
	1f, 1f,
	1f, 1f
};
const float mc2t[10*8] = {
	0f, 1f, 1f, 1f, 1f, 1f, 1f, 0f,
	0f, 1f, 1f, 0f, -1f, -1f, 0f, 0f,
	0f, 0f, -1f, -1f, 0f, 1f, 1f, 0f,
	0f, 1f, 0f, -1f, -1f, 0f, 1f, 0f,
	0f, 1f, 0f, -1f, 1f, 0f, -1f, 0f,
	0f, 0f, -1f, 1f, 0f, -1f, 1f, 0f,
	0f, 1f, -1f, 0f, 1f, -1f, 0f, 0f,
	0f, 1f, -1f, 1f, -1f, 1f, -1f, 0f,
	1f, 0f, 0f, 0f, 0f, 0f, -1f, 0f,
	0f, -1f, 0f, 0f, 0f, 0f, 0f, 1f
};
const float mb2[10*3] = {
	1f, 1f, 1f,
	0f, 1f, 1f,
	1f, 1f, 0f,
	1f, 0f, -1f,
	1f, 0f, -1f,
	1f, -1f, 0f,
	0f, 1f, -1f,
	1f, -1f, 1f,
	1f, 0f, 0f,
	0f, 0f, 1f
};
const float ma2t[6*10] = {
	1f, 2f, -1f, -1f, 1f, 1f, -2f, -1f, 1f, 0f,
	1f, 1f, 1f, -2f, -2f, 1f, 1f, 1f, 0f, 0f,
	1f, -1f, 2f, -1f, 1f, -2f, 1f, -1f, 0f, 0f,
	1f, -2f, 1f, 1f, 1f, 1f, -2f, 1f, 0f, 0f,
	1f, -1f, -1f, 2f, -2f, 1f, 1f, -1f, 0f, 0f,
	1f, 1f, -2f, 1f, 1f, -2f, 1f, 1f, 0f, 1f
};
const float mc2[8*10] = {
	0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 1f, 0f,
	1f, 1f, 0f, 1f, 1f, 0f, 1f, 1f, 0f, -1f,
	1f, 1f, -1f, 0f, 0f, -1f, -1f, -1f, 0f, 0f,
	1f, 0f, -1f, -1f, -1f, 1f, 0f, 1f, 0f, 0f,
	1f, -1f, 0f, -1f, 1f, 0f, 1f, -1f, 0f, 0f,
	1f, -1f, 1f, 0f, 0f, -1f, -1f, 1f, 0f, 0f,
	1f, 0f, 1f, 1f, -1f, 1f, 0f, -1f, -1f, 0f,
	0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 0f, 1f
};
const float ma2[10*6] = {
	1f, 1f, 1f, 1f, 1f, 1f,
	2f, 1f, -1f, -2f, -1f, 1f,
	-1f, 1f, 2f, 1f, -1f, -2f,
	-1f, -2f, -1f, 1f, 2f, 1f,
	1f, -2f, 1f, 1f, -2f, 1f,
	1f, 1f, -2f, 1f, 1f, -2f,
	-2f, 1f, 1f, -2f, 1f, 1f,
	-1f, 1f, -1f, 1f, -1f, 1f,
	1f, 0f, 0f, 0f, 0f, 0f,
	0f, 0f, 0f, 0f, 0f, 1f
};
const float mq2[10*2] = {
	1f, 6f,
	1f, 6f,
	-1f, 6f,
	-1f, 6f,
	-1f, 6f,
	1f, 6f,
	-1f, 6f,
	1f, 6f,
	1f, 1f,
	1f, 1f
};

#endif //C_BUILD_FLOAT_H
