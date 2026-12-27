// An empty __bundle left an instruction group with no members.
int64_t r;
void main(void) {
    __bundle { }
    r = 1;
}
