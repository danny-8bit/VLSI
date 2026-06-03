.RECIPEPREFIX := >

CXX = g++
CXXFLAGS = -O2 -std=c++11 -Wall -Wextra -fopenmp

TARGET = main

OBJS = main.o solution.o Graph.o Node.o Net.o

all: $(TARGET)

$(TARGET): $(OBJS)
>$(CXX) $(CXXFLAGS) -o $(TARGET) $(OBJS)

main.o: main.cpp solution.h
>$(CXX) $(CXXFLAGS) -c main.cpp

solution.o: solution.cpp solution.h Graph.h Node.h Net.h
>$(CXX) $(CXXFLAGS) -c solution.cpp

Graph.o: Graph.cpp Graph.h Node.h Net.h
>$(CXX) $(CXXFLAGS) -c Graph.cpp

Node.o: Node.cpp Node.h Net.h
>$(CXX) $(CXXFLAGS) -c Node.cpp

Net.o: Net.cpp Net.h Node.h
>$(CXX) $(CXXFLAGS) -c Net.cpp

clean:
>rm -f *.o $(TARGET)