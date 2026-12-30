/* rigid body in the hand, touching the parts that are already in place.  Used by the assembly lesson of the hangar.
   Everything is in millimetres and seconds, in the frame of the assembly (aircraft or bench jig) */
#ifndef ASMSIM_H
#define ASMSIM_H
#ifdef __cplusplus
extern "C" {
#endif
typedef struct AsmSim AsmSim;
AsmSim *asm_new(void);
void asm_free(AsmSim *);
/* distance grid of one part: value * scale = mm, negative inside, x runs fastest.  The data stay with the caller */
int asm_grid(AsmSim *, const float *origin, float h, const int *n, const signed char *q, float scale);
void asm_fixed(AsmSim *, const int *ids, int n);                          /* parts in place now */
void asm_plane(AsmSim *, const float *nd4, int on);                       /* bench top: n.p - d >= 0 is free */
void asm_body(AsmSim *, const float *pts, int n, const float *center);    /* surface points of the held part at its installed place */
void asm_pose(AsmSim *, const float *pose7);                              /* x y z of the centre, quaternion x y z w */
/* the checked way in: where the part touches on this way by design (press fits, glue faces) it is allowed to touch, plus slack */
float asm_way(AsmSim *, const float *poses7, int n, float slack);         /* returns the largest allowance */
/* the hand pulls towards the target like a soft spring; returns the push of the walls (0 = free) */
float asm_step(AsmSim *, const float *target7, float dt, float stiff, float amax, float *pose7);
/* the teacher's hand follows the way in T seconds with a small, natural error that dies out towards the seat; poses 60 times a second.  Returns the number of poses */
int asm_run(AsmSim *, const float *way7, int n, float T, float error_mm, float *out7, float *load, int cap);
float asm_depth(AsmSim *, const float *pose7, int with_allow, float *at3);  /* deepest overlap at a pose, mm (0 = free) */
int asm_touch(AsmSim *, float *pt3);                                      /* number of touching points in the last step and where */
#ifdef __cplusplus
}
#endif
#endif
