int roundUp(double value) => value.ceil();

int calcRate1(Student s) => 
    roundUp((s.oral + s.homework + s.activity) / 2);

int calcRate2(Student s) => roundUp((s.study1 + s.study2) / 2);

int calcWorkGrade(Student s) => 
    roundUp((calcRate1(s) + calcRate2(s)) / 2);

int calcSemesterResult(Student s) => 
    roundUp((calcWorkGrade(s) + s.exam) / 2);

int calcFinalResult(int sem1, int sem2) => 
    roundUp((sem1 + sem2) / 2);
