# Run with Rscript m3/checks-5.R. Only standard R packages are used.
# Code between BEGIN and END appears verbatim on the two teaching pages.
# Compare before rounding. Counts use independent enumeration where possible.
same <- function(a,b) {
  if (!isTRUE(all.equal(as.numeric(a),as.numeric(b),tolerance=1e-9)))
    stop(paste("Mismatch",paste(a,collapse=" "), "vs",paste(b,collapse=" ")))
}
grid <- function(values,n) as.matrix(expand.grid(rep(list(values),n)))
perms <- function(v) {
  if (length(v)==1L) return(matrix(v,1))
  do.call(rbind,lapply(seq_along(v),function(i) cbind(v[i],perms(v[-i]))))
}
area <- function(f,a,b) integrate(f,a,b,rel.tol=1e-11)$value

# probability.md, example 1. The fixed and stopped sample spaces.
# BEGIN
b <- as.matrix(expand.grid(0:1,0:1,0:1))
hits <- rowSums(b)
print(c(nrow(b), sum(b[,1]==1), sum(hits==0 | hits==3),
        sum(hits==1), sum(hits>=1)))
# END
words <- apply(b,1,paste0,collapse="")
same(sort(as.integer(words)),c(0,1,10,11,100,101,110,111))
stopifnot(setequal(words[b[,1]==1],c("100","101","110","111")),
          setequal(words[hits==1],c("100","010","001")),
          setequal(words[hits==0 | hits==3],c("000","111")))
same(c(2^3,2^2,2,choose(3,1),2^3-1),c(8,4,2,3,7))
same(table(hits),choose(3,0:3))
same(c(mean(hits==0),mean(hits<3),mean(hits==1),mean(hits>=1)),c(1,7,3,7)/8)
paths <- ifelse(b[,1]!=b[,2],substr(words,1,2),words)
stopifnot(setequal(paths,c("01","10","000","001","110","111")))
same(table(paths)/8,2^(-nchar(names(table(paths)))))
same(length(unique(paths)),6)
same(c(mean(paths=="01"),mean(paths=="001")),c(1/4,1/8))
# Variation: independent flags, a zero factor and the event algebra.
x <- grid(0:3,3)
same(mean(apply(x,1,prod)==0),1-(3/4)^3)
same(1-(3/4)^3,37/64)
a <- b[,1]==1
d <- b[,2]==1
e <- b[,3]==1
stopifnot(all(!(a|d)==(!a & !d)),all(!(a & d)==(!a | !d)),
          all((a & (d|e))==((a & d)|(a & e))))
same(mean(a|d|e),sum(colMeans(b))-sum(combn(3,2,function(i) mean(rowSums(b[,i])==2)))+mean(hits==3))
# probability.md, example 2. Separate check using individual records.
# BEGIN
n <- 40
a <- 26
b <- 23
both <- 14
either <- a+b-both
print(c(either,a-both,b-both,a+b-2*both,n-either)/n)
# END
id <- 1:n
A <- id<=a
B <- id %in% 13:35
same(c(sum(A),sum(B),sum(A&B)),c(a,b,both))
same(c(sum(A|B),sum(A&!B),sum(!A&B),sum(xor(A,B)),sum(!A&!B)),
     c(35,12,9,21,5))
same(c(mean(A|B),mean(A&!B),mean(!A&B),mean(xor(A,B)),mean(!A&!B)),
     c(.875,.3,.225,.525,.125))
same(mean(A|!B),1-(b-both)/n)
same(mean(A|!B),31/40)
same(mean(A[B]),14/23)
same(either+both-a,23)
possible <- 0:n
valid <- possible[outer(1,possible,function(i,j) j<=min(a,b) & n-a-b+j>=0)[1,]]
same(range(valid),c(9,23))
same(range(a+b-valid),c(26,40))
same(c(max(0,a+b-n),min(a,b)),range(valid))
# Alternative cases with a given independent success chance.
joint <- outer(c(.2,.8),c(.4,.6))
same(sum(joint[-1]),1-.2*.4)
same(sum(joint[-1]),.92)
same(joint[1,1],.08)
same(.8*.6,.48)
same(.8+.6-.8*.6,.92)
same(.92*.5,.46)
same((1-.46)*.5,.27)
same(sum(outer(c(.54,.46),c(.5,.5))[-1]),.73)
# probability.md, example 3. Distinct tiles sampled together.
# BEGIN
total <- choose(9,3)
ways <- choose(4,2)*choose(5,1)
print(c(total,ways))
print(round(c(dhyper(2,4,5,3),dhyper(0,4,5,3),
              1-dhyper(0,4,5,3)),3))
# END
draw <- combn(1:9,3)
nt <- colSums(draw<=4)
same(table(nt),choose(4,0:3)*choose(5,3:0))
same(c(total,ways,choose(5,3),total-choose(5,3)),c(84,30,10,74))
same(c(ncol(draw),sum(nt==2),sum(nt==0),sum(nt>=1)),c(84,30,10,74))
same(c(mean(nt==2),mean(nt==0),mean(nt>0)),c(ways,10,74)/total)
same(round(c(ways,10,74)/total,3),c(.357,.119,.881))
# Variations: pairs, ordered samples, three colours, dice and loaded faces.
pairs <- combn(1:9,2)
same(mean(colSums(pairs>4)==2),choose(5,2)/choose(9,2))
same(choose(5,2)/choose(9,2),5/18)
ab <- grid(1:6,2)
ab <- ab[ab[,1]!=ab[,2],]
same(c(nrow(ab),sum(ab[,2]>=ab[,1]+3)),c(30,6))
same(mean(ab[,2]>=ab[,1]+3),(3+2+1)/(6*5))
same(mean(ab[,2]>=ab[,1]+3),1/5)
colours <- combn(rep(1:3,c(2,3,4)),3)
same(mean(apply(colours,2,anyDuplicated)>0),1-2*3*4/84)
same(1-2*3*4/84,5/7)
s <- combn(rep(1:5,each=2),4)
same(mean(apply(s,2,anyDuplicated)>0),1-choose(5,4)*2^4/choose(10,4))
same(c(choose(5,4)*2^4,choose(10,4)),c(80,210))
same(1-80/210,13/21)
dice <- grid(1:4,2)
same(c(nrow(dice),sum(rowSums(dice)==6),sum(apply(dice,1,max)<=3),
       sum(apply(dice,1,max)==4)),c(16,3,9,7))
same(c(4^2,4-abs(6-5),3^2,4^2-3^2),c(16,3,9,7))
same(mean(rowSums(dice%%2==0)>0),1-(2/4)^2)
same(1-(2/4)^2,3/4)
same(mean(c(1,2,2,3,3,3)==3),3/sum(1:3))
same(3/sum(1:3),.5)
# probability.md, example 4. Return changes status. Enumerate both rounds.
# BEGIN
j <- 0:2
w <- dhyper(j,4,2,2)
none <- choose(2+j,2)/15
allFresh <- choose(4-j,2)/15
print(w*15)
print(round(c(1-sum(w*none),1-sum(w*allFresh)),3))
# END
pick <- combn(1:6,2)
left <- lapply(seq_len(ncol(pick)),function(i) setdiff(1:4,pick[,i]))
fresh <- sapply(left,function(ids) colSums(matrix(pick %in% ids,2)))
same(choose(6,2),15)
same(table(colSums(pick<=4)),w*15)
same(w*15,c(1,8,6))
same(15*none,c(1,3,6))
same(15*allFresh,c(6,3,1))
same(c(sum(fresh==0),sum(fresh==2),length(fresh)),c(61,36,225))
same(c(mean(fresh>0),mean(fresh<2)),c(1-sum(w*none),1-sum(w*allFresh)))
same(c(mean(fresh>0),mean(fresh<2)),c(164/225,.84))
same(round(mean(fresh>0),3),.729)
# probability.md, example 5. Integrate vertical slice lengths.
# BEGIN
p <- (12-4)^2/12^2
print(round(c(p,1-p,punif(27,0,45),1-2/pi),3))
# END
same(12^2,144)
same((12-4)^2,64)
same(p,area(function(x) pmax(0,x-4)+pmax(0,8-x),0,12)/144)
same(c(p,1-p),c(4/9,5/9))
same(punif(27,0,45),27/45)
same(27/45,.6)
same(1-2/pi,1-2/area(function(x) 2*sqrt(1-x^2),-1,1))
same(round(c(p,1-p,1-2/pi),3),c(.444,.556,.363))
same(area(function(x) 1-x,0,1),1/2)
same(area(function(x) 1-x^2,0,1),2/3)
same(area(function(x) x-x^2,0,1)/.5,1/3)
same((1/2-1/3)/(1/2),1/3)
# probability.md, checks 1-3. Test closure, then enumerate seatings and matches.
omega <- 1:5
blocks <- list(1:2,3:5)
fam <- c(list(integer(0),omega),blocks)
inFam <- function(s) any(vapply(fam,function(z) setequal(s,z),logical(1)))
for (i in fam) {
  stopifnot(inFam(setdiff(omega,i)))
  for (j in fam) stopifnot(inFam(union(i,j)))
}
same(length(fam),2^length(blocks))
same(sum(choose(5,0:5)),2^5)
same(2^5,32)
seats <- perms(1:6)
same(mean(rowSums(seats[,3:4]<=2)==2),factorial(2)*factorial(4)/factorial(6))
same(factorial(2)*factorial(4)/factorial(6),1/15)
circle <- cbind(1,perms(2:7))
adj <- apply(circle,1,function(v) {
  z <- c(v,v[1:2])<=3
  any(z[1:7]&z[2:8]&z[3:9])
})
same(mean(adj),factorial(4)*factorial(3)/factorial(6))
same(mean(adj),1/5)
z <- perms(1:4)
same(sum(apply(z,1,function(v) all(v!=1:4))),9)
same(sum((-1)^(0:4)*choose(4,0:4)*factorial(4:0)),9)
same(9/factorial(4),3/8)

# Supplementary checks for the numerical variations.
# probability.md, examples 1-3. Bounds, conditional counts and route events.
same(mean(hits==1),3/8)
same(c(sum(A&!B),sum(B&!A),sum(A&B),sum(!A&!B)),c(12,9,14,5))
same(a+b-both,35)
same(c(a-both,b-both),c(12,9))
same(c(a,b,both),c(26,23,14))
same(mean(A|B)>=26/40,TRUE)
same(mean(A&B)>=9/40,TRUE)
same(mean((A&!B)|(!A&B)),mean(A&!B)+mean(!A&B))
g <- grid(0:1,4)
pr <- apply(g,1,function(i) prod(ifelse(i==1,c(.8,.6,.5,.5),c(.2,.4,.5,.5))))
old <- (g[,1]==1 | g[,2]==1) & g[,3]==1
same(c(sum(pr[old]),sum(pr[!old & g[,4]==1]),sum(pr[old | g[,4]==1])),
     c(.46,.27,.73))
same(sum(apply(colours,2,anyDuplicated)==0),24)
same(sum(ab[,2]>=ab[,1]+3),6)
same(sum(dice[,1]==2 & dice[,2]==4)+sum(dice[,1]==3 & dice[,2]==3)+
     sum(dice[,1]==4 & dice[,2]==2),3)
# probability.md, examples 4-5 and checks
same(c(225-61,1-36/225),c(164,.84))
same(area(function(x) x-x*x,0,1),1/6)
same(12-4,8)
same(c(2*1,2^2/2),c(2,2))
same(factorial(4),24)

# combinatorics.md, example 1. Allowed digits are 0,1,2,3,4,5.
# BEGIN
d <- expand.grid(a=0:5,b=0:5,c=0:5)
ok <- with(d,a!=0 & a!=b & a!=c & b!=c)
print(c(sum(d$a!=0),sum(ok),sum(ok & d$c%%2==0)))
# END
same(c(5*6^2,5*5*4,5*4+2*4*4),c(180,100,52))
same(c(sum(d$a!=0),sum(ok),sum(ok & d$c%%2==0)),c(180,100,52))
same(c(sum(ok & d$c==0),sum(ok & d$c %in% c(2,4))),c(20,32))
same(nrow(grid(1:5,3)),5^3)
same(sum(apply(grid(1:5,3),1,anyDuplicated)==0),5*4*3)
same(c(5^3,5*4*3,2*4*4),c(125,60,32))
same(sum(ok & d$c %in% c(2,4) & d$b!=0)+sum(ok & d$c %in% c(2,4) & d$b==0),32)
same(nrow(expand.grid(1:2,1:3,1:3,1:4)),2*3^2*4)
same(2*3^2*4,72)
codes <- grid(1:5,4)
same(sum(rowSums(codes>3)>0),5^4-3^4)
same(5^4-3^4,544)
same(sum(rowSums(codes>3)==1),4*2*3^3)
same(4*2*3^3,216)
same(sum(rowSums(d[,1:2]==0)==0 & d$c==0),25)
same(5^2,25)
same(nrow(grid(1:3,2))+nrow(grid(1:3,3)),3^2+3^3)
same(3^2+3^3,36)
# Example 2. A team with representation and optional posts.
# BEGIN
teams <- choose(9,4)-choose(6,4)
print(c(choose(9,4),teams,teams*4*3,choose(9,4)-choose(7,2)))
# END
teamsAll <- combn(1:9,4)
some <- colSums(teamsAll<=3)>0
forbidden <- colSums(teamsAll<=2)==2
same(c(ncol(teamsAll),sum(!some),sum(some),sum(forbidden),sum(!forbidden)),
     c(126,15,111,21,105))
same(sum(some),teams)
same(sum(!forbidden),choose(9,4)-choose(7,2))
roles <- grid(1:9,3)
same(sum(apply(roles,1,anyDuplicated)==0),9*8*7)
same(9*8*7,504)
duo <- which(outer(1:4,1:4,"!="),arr.ind=TRUE)
same(sum(some)*nrow(duo),teams*4*3)
same(teams*4*3,1332)
same(sum(colSums(teamsAll<=3)==2),choose(3,2)*choose(6,2))
same(choose(3,2)*choose(6,2),45)
same(sum(some)/ncol(teamsAll),37/42)
A <- 1:13
B <- 9:19
same(length(setdiff(1:24,union(A,B))),24-(13+11-5))
same(c(length(intersect(A,B)),length(union(A,B)),24-length(union(A,B))),c(5,19,5))
# Example 3. Named teams and arrangements.
# BEGIN
print(c(factorial(6),choose(6,3)*2^4,
        factorial(7)/(factorial(3)*factorial(2)^2)))
# END
arr <- perms(1:6)
same(nrow(arr),factorial(6))
same(nrow(arr),720)
teams2 <- grid(0:1,10)
same(sum(rowSums(teams2[,1:6])==3),choose(6,3)*2^4)
same(c(choose(6,3),2^4,choose(6,3)*2^4),c(20,16,320))
colseq <- grid(1:3,7)
same(sum(rowSums(colseq==1)==3 & rowSums(colseq==2)==2),factorial(7)/(factorial(3)*factorial(2)^2))
same(choose(7,3)*choose(4,2),210)
same(sum(abs(max.col(arr==1)-max.col(arr==2))==1),2*factorial(5))
same(2*factorial(5),240)
same(sum(abs(max.col(arr==1)-max.col(arr==2))>1),480)
same(720-240,480)
same(sum(arr[,1]==1 & arr[,6]==2),factorial(4))
same(factorial(4),24)
same(sum(arr[,1]==1),factorial(5))
same(factorial(5),120)
same(sum(arr[,1]==1 & (arr[,2]==2|arr[,6]==2)),2*factorial(4))
same(2*factorial(4),48)
same(48/120,2/5)
# Example 4. Uniform allocations to four labelled boxes.
# BEGIN
k <- 1:4
count <- choose(4,k)*choose(4,k-1)
weight <- count*dbinom(0,k,.5)
print(count)
print(c(sum(count),sum(weight)/sum(count)))
print(round(weight/sum(weight),4))
# END
allot <- grid(0:5,4)
allot <- allot[rowSums(allot)==5,]
used <- rowSums(allot>0)
same(table(used),count)
same(count,c(4,24,24,4))
same(nrow(allot),choose(8,3))
same(nrow(allot),56)
same(sum(used==4),choose(4,3))
same(sum(used==4),4)
same(mean(used==4),1/14)
same(mean(used==2),3/7)
same(nrow(grid(1:4,5)),4^5)
same(4^5,1024)
same(sum(allot[,1]>=2),choose(6,3))
same(choose(6,3),20)
same(sum(allot[,1]<=2),56-choose(5,3))
same(56-choose(5,3),46)
g <- grid(0:1,4)
notify <- sapply(seq_len(nrow(allot)),function(i) rowSums(g[,allot[i,]>0,drop=FALSE]))
tab <- table(rep(used,each=nrow(g)),as.vector(notify))
joint <- outer(k,0:4,function(i,j) count[i]*dbinom(j,i,.5)/sum(count))
same(tab/sum(tab),joint)
same(weight,count/2^k)
same(weight,c(2,6,3,1/4))
same(mean(notify==0),sum(weight)/56)
same(mean(notify==0),45/224)
same(tab[,1]/sum(tab[,1]),weight/sum(weight))
same(weight/sum(weight),c(8,24,12,1)/45)
same(joint[2,2],3/14)
same(joint[2,2],24/56*2/4)
# Example 5. Two lines, specified kinds and restricted paths.
# BEGIN
total <- choose(10,3)
good <- total-choose(4,3)-choose(6,3)
print(c(total,good,good/total))
print(round(dhyper(1:4,4,6,7),4))
# END
pts <- combn(1:10,3)
r <- colSums(pts<=4)
same(table(r),c(20,60,36,4))
same(sum(r>0 & r<3),good)
same(choose(4,2)*6+4*choose(6,2),good)
same(c(total,good,good/total),c(120,96,.8))
hands <- combn(1:10,7)
hit <- colSums(hands<=4)
same(table(hit),choose(4,1:4)*choose(6,6:3))
same(table(hit)/ncol(hands),dhyper(1:4,4,6,7))
same(range(hit),c(1,4))
same(table(hit),c(4,36,60,20))
same(mean(hit==2),.3)
same(sum(r==2),36)
same(choose(4,2)*6,36)
prob <- function(v) .4^sum(v)*.6^(length(v)-sum(v))
paths <- grid(0:1,4)
w <- apply(paths,1,prob)
same(sum(w[rowSums(paths)==2]),dbinom(2,4,.4))
same(sum(w[rowSums(paths)>=2]),1-pbinom(1,4,.4))
same(sum(w[rowSums(paths)==2 & paths[,4]==1]),dnbinom(2,2,.4))
same(c(choose(4,2)*.4^2*.6^2,1-.6^4-4*.4*.6^3,choose(3,1)*.4^2*.6^2),
     c(.3456,.5248,.1728))
same(c(dbinom(2,4,.4),1-pbinom(1,4,.4),dnbinom(2,2,.4)),c(.3456,.5248,.1728))
# combinatorics.md, checks 1-3
same((1+sqrt(1+8*55))/2,11)
same(ncol(combn(1:11,2)),55)
same(choose(11,2),55)
same(sum(colSums(teamsAll==1)>0),choose(8,3))
same(choose(8,3),56)
same(choose(6,3)/2,10)
same(sum(colSums(combn(1:6,3)==1)==1),10)
same(sum(rowSums(allot>0)==3),24)
same(choose(4,3)*choose(4,2),24)

# combinatorics.md, examples 1, 2 and 4
nd <- grid(1:5,3)
same(sum(apply(nd,1,anyDuplicated)==0 & nd[,3]%%2==0),2*4*3)
same(2*4*3,24)
same(choose(3,2)*choose(6,2),45)
same(sum(c(2,0,1,2)),5)
same(weight[2]/weight[3],2)
same(mean(notify==0),45/224)

# cheat-sheet.md. There are no worked numbers on the sheet.
# Independent numerical checks of the formulas and commands on test data.
# Discrete distributions, trial counts, strict cutoffs and the mode.
p <- .32
q <- 1-p
j <- 0:15
bp <- dbinom(j,15,p)
same(bp,choose(15,j)*p^j*q^(15-j))
same(sum(bp[j<6]),pbinom(5,15,p))
same(sum(bp[j>=6]),1-pbinom(5,15,p))
same(sum(bp[j>=1]),1-q^15)
same(which.max(bp)-1,ceiling(15*p-q))
same(dgeom(3,p),q^3*p)
same(dnbinom(5,3,p),choose(7,2)*p^3*q^5)
mom <- function(x,w,m,v) {
  same(sum(w),1)
  same(sum(w*x),m)
  same(sum(w*(x-m)^2),v)
  same(sum(w*x^2)-sum(w*x)^2,v)
}
mom(j,bp,15*p,15*p*q)
i <- 1:500
mom(i,dgeom(i-1,p),1/p,q/p^2)
mom(i,dnbinom(i-3,3,p),3/p,3*q/p^2)
lam <- 2.4
mom(0:90,dpois(0:90,lam),lam,lam)
same(dpois(j,lam),exp(-lam)*lam^j/factorial(j))
same(pexp(2,lam,lower.tail=FALSE),exp(-2*lam))
for (z in list(list(function(x) dunif(x,2,7),2,7,4.5,25/12),
               list(function(x) dexp(x,lam),0,Inf,1/lam,1/lam^2),
               list(function(x) dnorm(x,1,2),-Inf,Inf,1,4))) {
  f <- z[[1]]
  same(area(function(x) x*f(x),z[[2]],z[[3]]),z[[4]])
  same(area(function(x) (x-z[[4]])^2*f(x),z[[2]],z[[3]]),z[[5]])
}
s <- sqrt(200*p*q)
z <- (70-200*p)/s
same(dnorm(z)/s,exp(-z^2/2)/sqrt(2*pi*200*p*q))
same(pnorm(z)-pnorm(-1),area(dnorm,-1,z))

# R summaries, sample variance, quantiles, fits and paired data.
x <- c(3,5,7,8,9,12,13,15)
y <- c(2,4,8,9,5,7,12,11)
n <- length(x)
m <- length(y)
v <- n-1
same(quantile(x,c(.25,.5,.75),type=2),c(mean(x[2:3]),mean(x[4:5]),mean(x[6:7])))
same(quantile(x,.4,type=2),sort(x)[ceiling(.4*n)])
same(var(x),sum((x-mean(x))^2)/v)
same(var(x)*(n-1)/n,mean(x^2)-mean(x)^2)
same(sum((x-mean(x))*(y-mean(y)))/v,cov(x,y))
same(var(3*x-2*y),9*var(x)+4*var(y)-12*cov(x,y))
same(cor(x,y),cov(x,y)/(sd(x)*sd(y)))
slope <- cor(x,y)*sd(y)/sd(x)
same(coef(lm(y~x)),c(mean(y)-slope*mean(x),slope))
same(residuals(lm(y~x)),y-mean(y)-slope*(x-mean(x)))
# Tests and intervals, including both tails.
alpha <- .06
a <- alpha/2
m0 <- 8
sigma <- 4
z <- qnorm(1-a)
same(pnorm(z,lower.tail=FALSE),a)
same(pt(qt(1-a,v),v,lower.tail=FALSE),a)
same(pf(qt(1-a,v)^2,1,v,lower.tail=FALSE),2*a)
same(pchisq(qchisq(1-a,v),v,lower.tail=FALSE),a)
z0 <- (mean(x)-m0)*sqrt(n)/sigma
same(2*pnorm(-abs(z0)),2*area(dnorm,abs(z0),Inf))
same(mean(x)+c(-1,1)*z*sigma/sqrt(n),qnorm(c(a,1-a),mean(x),sigma/sqrt(n)))
same(mean(x)+c(-1,1)*z*sd(x)/sqrt(n),qnorm(c(a,1-a),mean(x),sd(x)/sqrt(n)))
fit <- t.test(x,mu=m0,conf.level=1-alpha)
same(fit$statistic,(mean(x)-m0)*sqrt(n)/sd(x))
same(fit$conf.int,mean(x)+c(-1,1)*qt(1-a,v)*sd(x)/sqrt(n))
same(t.test(x,y,paired=TRUE)$statistic,t.test(x-y)$statistic)
same(var.test(x,y)$statistic,var(x)/var(y))
same(qf(a,v,m-1),1/qf(1-a,m-1,v))
sp2 <- (v*var(x)+(m-1)*var(y))/(n+m-2)
same(t.test(x,y,var.equal=TRUE)$statistic,(mean(x)-mean(y))/sqrt(sp2*(1/n+1/m)))
z0 <- (mean(x)-mean(y))/sqrt(var(x)/n+var(y)/m)
same(t.test(x,y)$statistic,z0)
same(pnorm(z0),area(dnorm,-Inf,z0))
bounds <- v*var(x)/qchisq(c(1-a,a),v)
same(pchisq(v*var(x)/bounds,v),c(1-a,a))
p0 <- .35
n <- 180
k <- 71
p <- k/n
z0 <- (p-p0)/sqrt(p0*(1-p0)/n)
same(pnorm(z0),pnorm(k,n*p0,sqrt(n*p0*(1-p0))))
same(p+c(-1,1)*z*sqrt(p*(1-p)/n),qnorm(c(a,1-a),p,sqrt(p*(1-p)/n)))
same(max((0:100)/100*(1-(0:100)/100)),.5*(1-.5))
# Pearson goodness of fit and independence. Adjust degrees of freedom when fitted.
obs <- c(24,25,31,20)
probs <- c(.2,.3,.3,.2)
stat <- sum((obs-sum(obs)*probs)^2/(sum(obs)*probs))
v <- length(obs)-1
same(chisq.test(obs,p=probs)$statistic,stat)
same(chisq.test(obs,p=probs)$p.value,1-pchisq(stat,v))
same(pchisq(qchisq(1-alpha,v),v),1-alpha)
v <- length(obs)-1-1
same(1-pchisq(stat,v),area(function(t) dchisq(t,v),stat,Inf))
tab <- matrix(c(15,22,17,13,16,21),2)
expected <- outer(rowSums(tab),colSums(tab))/sum(tab)
stopifnot(all(expected>=5))
fit <- chisq.test(tab,correct=FALSE)
same(fit$expected,expected)
same(fit$statistic,sum((tab-expected)^2/expected))
same(fit$parameter,(nrow(tab)-1)*(ncol(tab)-1))
# Added on the site: probability.md, neither feature and a missing probability; keys for three and four hooks.
stopifnot(all.equal(5/40, 0.125), all.equal(0.875 - 0.65 + 0.35, 23/40), all.equal(1 - (1 - 0.46)*(1 - 0.5), 0.73))
matches <- function(n) { o <- as.matrix(expand.grid(rep(list(1:n), n))); o <- o[apply(o, 1, function(r) length(unique(r)) == n), ]
  mean(rowSums(o == col(o)) == 0) }
stopifnot(all.equal(matches(3), 1/3), all.equal(matches(4), 3/8))
# combinatorics.md, example 4: no notifications, then the law given that.
w <- choose(4, 1:4)*choose(4, 0:3)/2^(1:4)
stopifnot(all.equal(sum(w), 11.25), all.equal(sum(w)/56, 45/224), all.equal(w/sum(w), c(8, 24, 12, 1)/45))

cat("All checks passed.\n")
