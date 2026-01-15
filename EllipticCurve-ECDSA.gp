/*1. Define Curve*/
pC = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F;
a = 0;
b = 7;

E = ellinit([a,b], pC)
m=Mod(763217233971800881829493970507836956890997621394277538603807724983679199890082, pC)
/*m= lift(Mod(m_large, pC \ Kenc));*/   /* force into encodable range */

/*2. Base Point G*/
G=[Mod(55066263022277343669578718895168534326250603453777594175500187360389116729240, pC),Mod(32670510020758816978083085130507043184471273380659243275938904335757337482424,pC)]

/*3. Key Generation*/
d = random(pC-1)+1;
Q = ellmul(E, G, d);

/*4. Map message to point*/
/*Pm = ellmul(E, G, m)*/
/* Start the x-coordinate search from m */
  x = m;
  
  /* Flag to track if a point is found */
  point_found = 0;
  
  /* Try and increment loop */
  while (!point_found,RHS = Mod((x^3 + a*x + b), pC);if (kronecker(lift(RHS), pC) == 1,y = sqrt(Mod(RHS, pC));Pm = [x, y];point_found = 1;x = x + 1;));

  /* Print the result */
	print("Original message m: ", m);
	print("Mapped point Pm: ", Pm);

print("is on Curve=",ellisoncurve(E,Pm));

/*5. Encryption*/
k = random(pC-1)+1

C1 = ellmul(E, G, k)
C2 = elladd(E, Pm, ellmul(E, Q, k))

/*6. Decryption*/
Pm_dec = ellsub(E, C2, ellmul(E, C1, d))

/*7. Verification*/
print("Verification Pm_dec == Pm")
Pm_dec == Pm

n = lift(ellorder(E, G)); 
r=0;
s=0;
while(r==0 && s==0,k = random(n-1) + 1;R = ellmul(E, G, k);r = lift(Mod(lift(R[1]), n));s = lift((lift(m) + d*r) * lift(Mod(k,n)^(-1)));break;);

print("r and s values:",[r, s]);


/*9. ECDSA Signature Verification*/
print("w=",w = lift(Mod(s,n)^(-1))); \\To compute k= (m+rd)s^(-1)
print("u1=",u1 = lift(m*w));
print("u2=",u2 = lift(r*w));

P = elladd(E, ellmul(E, G, u1), ellmul(E, Q, u2))

print("Verification Mod(P[1], n) == r")
Mod(P[1], n) == r

