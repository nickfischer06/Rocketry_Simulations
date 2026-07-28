function [c,ceq] = nonlconStability(x,motors,targetMargin)

%This script takes violation term from objectiveFunction.m as a gamultiobj
%nonlinear inequality constraint: c <= 0 if feasible.
%Enforces >= 1 caliber stability margin AND fin flutter velocity safely
%above rocket's predicted max velocity.

[~, violation] = objectiveFunction(x,motors,targetMargin);
c = violation;
ceq = [];
end